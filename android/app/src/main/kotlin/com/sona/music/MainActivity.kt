package com.sona.music

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ContentUris
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.database.ContentObserver
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Color
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaMetadataRetriever
import android.media.MediaPlayer
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.io.BufferedReader
import java.io.File
import java.io.FileOutputStream
import java.io.InputStreamReader
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder
import java.security.MessageDigest
import java.util.Locale
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    companion object {
        private const val METHOD_CHANNEL = "com.auraglass.music/engine"
        private const val EVENT_CHANNEL = "com.auraglass.music/events"
        private const val REQ_AUDIO_PERMISSION = 4102
        private const val NOTIF_CHANNEL_ID = "sona_playback_channel"
        private const val NOTIF_ID = 7071

        private val AUDIO_EXTENSIONS = setOf(
            "mp3", "m4a", "aac", "flac", "wav", "ogg", "opus", "wma", "amr", "m4b", "aiff", "alac"
        )
        private val EXCLUDED_PATH_KEYWORDS = listOf(
            "/ringtones/", "/notifications/", "/alarms/", "/android/data/",
            "/call_rec", "/callrecording", "/voice_notes/", "/audiobooks/system"
        )

        @Volatile
        private var instance: MainActivity? = null

        fun dispatchRemoteControl(cmd: String) {
            instance?.emitEvent(
                mapOf(
                    "type" to "remote_control",
                    "command" to cmd
                )
            )
        }
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private val ioExecutor = Executors.newSingleThreadExecutor()
    private val coverExecutor = Executors.newSingleThreadExecutor()

    private var eventSink: EventChannel.EventSink? = null
    private var pendingPermResult: MethodChannel.Result? = null
    private var mediaObserver: ContentObserver? = null
    private var mediaChangeDebouncer: Runnable? = null

    private var mediaPlayer: MediaPlayer? = null
    private var currentSourceKey: String? = null
    private var audioManager: AudioManager? = null
    private var focusRequest: AudioFocusRequest? = null
    private var volumeLevel: Float = 1.0f

    private var notificationManager: NotificationManager? = null
    private var notificationEnabled: Boolean = true
    private var lastTitle: String = "Sona"
    private var lastArtist: String = "سُنا"
    private var lastCoverPath: String? = null
    private var lastCoverAsset: String? = null
    private var lastPlaying: Boolean = false

    private val progressRunnable = object : Runnable {
        override fun run() {
            val mp = mediaPlayer
            if (mp != null && mp.isPlaying) {
                emitEvent(
                    mapOf(
                        "type" to "playback",
                        "positionMs" to mp.currentPosition,
                        "durationMs" to mp.duration.coerceAtLeast(0),
                        "isPlaying" to true,
                        "completed" to false
                    )
                )
                mainHandler.postDelayed(this, 250L)
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        instance = this
        WindowCompat.setDecorFitsSystemWindows(window, false)
        window.statusBarColor = Color.TRANSPARENT
        window.navigationBarColor = Color.TRANSPARENT
        audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        createNotificationChannel()
        registerMediaObserver()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasAudioPermission" -> result.success(hasAudioPermission())
                    "requestAudioPermission" -> requestAudioPermission(result)
                    "openAppSettings" -> {
                        try {
                            val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                data = Uri.fromParts("package", packageName, null)
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "scanDeviceAudio" -> {
                        val strictDupe = call.argument<Boolean>("strictDupe") ?: true
                        if (!hasAudioPermission()) {
                            result.success(
                                mapOf(
                                    "permissionGranted" to false,
                                    "tracks" to emptyList<Map<String, Any?>>(),
                                    "blockedDuplicates" to emptyList<Map<String, Any?>>(),
                                    "extractedCovers" to 0,
                                    "mediaStoreCount" to 0,
                                    "filesQueryCount" to 0,
                                    "directScanCount" to 0,
                                    "volumeCount" to 0,
                                    "androidSdk" to Build.VERSION.SDK_INT,
                                    "errorMessage" to "Audio permission not granted",
                                    "scanTimestamp" to System.currentTimeMillis()
                                )
                            )
                        } else {
                            ioExecutor.execute {
                                val scan = performSmartDeviceScan(strictDupe)
                                mainHandler.post { result.success(scan) }
                            }
                        }
                    }
                    "playSource" -> {
                        val contentUri = call.argument<String>("contentUri")
                        val assetPath = call.argument<String>("assetPath")
                        val looping = call.argument<Boolean>("looping") ?: false
                        val startPosMs = call.argument<Int>("startPosMs") ?: 0
                        playSource(contentUri, assetPath, looping, startPosMs, result)
                    }
                    "pause" -> {
                        try {
                            mediaPlayer?.let {
                                if (it.isPlaying) it.pause()
                                emitEvent(
                                    mapOf(
                                        "type" to "playback",
                                        "positionMs" to it.currentPosition,
                                        "durationMs" to it.duration.coerceAtLeast(0),
                                        "isPlaying" to false,
                                        "completed" to false
                                    )
                                )
                            }
                            mainHandler.removeCallbacks(progressRunnable)
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "resume" -> {
                        try {
                            requestAudioFocus()
                            mediaPlayer?.let {
                                it.start()
                                startProgressTicker()
                            }
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "seekTo" -> {
                        val posMs = call.argument<Int>("positionMs") ?: 0
                        try {
                            mediaPlayer?.seekTo(posMs.coerceAtLeast(0))
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "stop" -> {
                        releasePlayer()
                        notificationManager?.cancel(NOTIF_ID)
                        result.success(true)
                    }
                    "setVolume" -> {
                        val v = (call.argument<Double>("volume") ?: 1.0).toFloat().coerceIn(0f, 1f)
                        volumeLevel = v
                        mediaPlayer?.setVolume(v, v)
                        result.success(true)
                    }
                    "updateNowPlaying" -> {
                        lastTitle = call.argument<String>("title") ?: "Sona"
                        lastArtist = call.argument<String>("artist") ?: "سُنا"
                        lastPlaying = call.argument<Boolean>("isPlaying") ?: false
                        lastCoverPath = call.argument<String>("coverFilePath")
                        lastCoverAsset = call.argument<String>("coverAsset")
                        notificationEnabled = call.argument<Boolean>("showNotification") ?: true
                        ioExecutor.execute {
                            val bmp = loadCoverBitmap(lastCoverPath, lastCoverAsset)
                            mainHandler.post {
                                SonaWidgetProvider.updateAll(
                                    this,
                                    lastTitle,
                                    lastArtist,
                                    lastPlaying,
                                    bmp
                                )
                                if (notificationEnabled) {
                                    postMediaNotification(lastTitle, lastArtist, lastPlaying, bmp)
                                } else {
                                    notificationManager?.cancel(NOTIF_ID)
                                }
                            }
                        }
                        result.success(true)
                    }
                    "fetchOnlineLyrics" -> {
                        val title = call.argument<String>("title") ?: ""
                        val artist = call.argument<String>("artist") ?: ""
                        ioExecutor.execute {
                            val response = fetchLyricsFromLrclib(title, artist)
                            mainHandler.post { result.success(response) }
                        }
                    }
                    "saveState" -> {
                        val json = call.argument<String>("json") ?: "{}"
                        ioExecutor.execute {
                            val ok = try {
                                File(filesDir, "sona_state.json").writeText(json)
                                true
                            } catch (_: Exception) {
                                false
                            }
                            mainHandler.post { result.success(ok) }
                        }
                    }
                    "loadState" -> {
                        ioExecutor.execute {
                            val data = try {
                                val f = File(filesDir, "sona_state.json")
                                if (f.exists()) f.readText() else null
                            } catch (_: Exception) {
                                null
                            }
                            mainHandler.post { result.success(data) }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                NOTIF_CHANNEL_ID,
                "Sona Playback Controls",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Quick playback controls for Sona Music Player"
                setShowBadge(false)
            }
            notificationManager?.createNotificationChannel(channel)
        }
    }

    private fun loadCoverBitmap(filePath: String?, assetPath: String?): Bitmap? {
        try {
            if (!filePath.isNullOrBlank()) {
                val f = File(filePath)
                if (f.exists()) return BitmapFactory.decodeFile(f.absolutePath)
            }
            if (!assetPath.isNullOrBlank()) {
                assets.open("flutter_assets/$assetPath").use {
                    return BitmapFactory.decodeStream(it)
                }
            }
        } catch (_: Exception) {
        }
        return BitmapFactory.decodeResource(resources, R.mipmap.ic_launcher)
    }

    private fun postMediaNotification(
        title: String,
        artist: String,
        isPlaying: Boolean,
        coverBmp: Bitmap?
    ) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
                != PackageManager.PERMISSION_GRANTED
            ) {
                return
            }
        }
        try {
            val openIntent = Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val contentPending = PendingIntent.getActivity(
                this,
                200,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val prevAction = Notification.Action.Builder(
                R.drawable.ic_sona_prev,
                "Prev",
                SonaWidgetProvider.actionPendingIntent(this, SonaWidgetProvider.ACTION_PREV, 201)
            ).build()
            val toggleAction = Notification.Action.Builder(
                if (isPlaying) R.drawable.ic_sona_pause else R.drawable.ic_sona_play,
                if (isPlaying) "Pause" else "Play",
                SonaWidgetProvider.actionPendingIntent(this, SonaWidgetProvider.ACTION_TOGGLE, 202)
            ).build()
            val nextAction = Notification.Action.Builder(
                R.drawable.ic_sona_next,
                "Next",
                SonaWidgetProvider.actionPendingIntent(this, SonaWidgetProvider.ACTION_NEXT, 203)
            ).build()

            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(this, NOTIF_CHANNEL_ID)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(this)
            }

            builder
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(title)
                .setContentText(artist)
                .setSubText("Sona")
                .setContentIntent(contentPending)
                .setOngoing(isPlaying)
                .setOnlyAlertOnce(true)
                .addAction(prevAction)
                .addAction(toggleAction)
                .addAction(nextAction)
                .setVisibility(Notification.VISIBILITY_PUBLIC)

            if (coverBmp != null) {
                builder.setLargeIcon(coverBmp)
            }
            builder.setStyle(
                Notification.MediaStyle().setShowActionsInCompactView(0, 1, 2)
            )

            notificationManager?.notify(NOTIF_ID, builder.build())
        } catch (_: Exception) {
        }
    }

    private fun fetchLyricsFromLrclib(title: String, artist: String): Map<String, Any?> {
        return try {
            val encTrack = URLEncoder.encode(title.trim(), "UTF-8")
            val encArtist = URLEncoder.encode(artist.trim(), "UTF-8")
            val url = URL("https://lrclib.net/api/get?track_name=$encTrack&artist_name=$encArtist")
            val conn = (url.openConnection() as HttpURLConnection).apply {
                connectTimeout = 7000
                readTimeout = 7000
                requestMethod = "GET"
                setRequestProperty("User-Agent", "SonaMusicPlayer/1.1.1")
            }
            val code = conn.responseCode
            if (code !in 200..299) {
                conn.disconnect()
                return mapOf("ok" to false, "lines" to emptyList<String>(), "source" to "lrclib")
            }
            val body = BufferedReader(InputStreamReader(conn.inputStream)).use { it.readText() }
            conn.disconnect()
            val obj = JSONObject(body)
            val synced = obj.optString("syncedLyrics", "")
            val plain = obj.optString("plainLyrics", "")
            val raw = if (synced.isNotBlank()) synced else plain
            val lines = raw
                .lines()
                .map { it.replace(Regex("^\\[\\d{2}:\\d{2}(\\.\\d{1,3})?]\\s*"), "").trim() }
                .filter { it.isNotBlank() }
                .take(80)
            mapOf(
                "ok" to lines.isNotEmpty(),
                "lines" to lines,
                "synced" to synced.isNotBlank(),
                "source" to "LRCLIB"
            )
        } catch (_: Exception) {
            mapOf("ok" to false, "lines" to emptyList<String>(), "source" to "offline")
        }
    }

    private fun requiredAudioPermission(): String {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            Manifest.permission.READ_MEDIA_AUDIO
        } else {
            Manifest.permission.READ_EXTERNAL_STORAGE
        }
    }

    private fun hasAudioPermission(): Boolean {
        return ContextCompat.checkSelfPermission(this, requiredAudioPermission()) ==
            PackageManager.PERMISSION_GRANTED
    }

    private fun requestAudioPermission(result: MethodChannel.Result) {
        if (hasAudioPermission()) {
            result.success(true)
            return
        }
        pendingPermResult = result
        ActivityCompat.requestPermissions(this, arrayOf(requiredAudioPermission()), REQ_AUDIO_PERMISSION)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_AUDIO_PERMISSION) {
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermResult?.success(granted)
            pendingPermResult = null
        }
    }

    private fun registerMediaObserver() {
        if (mediaObserver != null) return
        mediaObserver = object : ContentObserver(mainHandler) {
            override fun onChange(selfChange: Boolean, uri: Uri?) {
                super.onChange(selfChange, uri)
                mediaChangeDebouncer?.let { mainHandler.removeCallbacks(it) }
                mediaChangeDebouncer = Runnable {
                    emitEvent(
                        mapOf(
                            "type" to "media_changed",
                            "uri" to (uri?.toString() ?: ""),
                            "timestamp" to System.currentTimeMillis()
                        )
                    )
                }
                mainHandler.postDelayed(mediaChangeDebouncer!!, 1500L)
            }
        }
        try {
            contentResolver.registerContentObserver(
                MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                true,
                mediaObserver!!
            )
        } catch (_: Exception) {
        }
    }

    private data class CandidateAudio(
        val idKey: String,
        val contentUri: String,
        val filePath: String?,
        val displayName: String,
        val title: String,
        val artist: String,
        val album: String,
        val albumId: Long,
        val durationMs: Long,
        val sizeBytes: Long,
        val dateAddedSec: Long,
        val mimeType: String,
        val source: String
    )

    /**
     * Ultra-fast two-phase multi-volume scanner:
     * 1) Scans ALL MediaStore.Audio.Media volumes (internal + SD cards) WITHOUT strict IS_MUSIC filter.
     * 2) Scans MediaStore.Files for audio extensions missed by MediaStore audio indexing (Telegram, Chrome, OPUS, M4A, FLAC).
     * 3) Walks common music/download/Telegram folders directly and triggers MediaScannerConnection on newly found files.
     * 4) Enriches embedded album art & genre asynchronously in background so UI populates in < 1 second!
     */
    private fun performSmartDeviceScan(strictDupe: Boolean): Map<String, Any?> {
        val candidates = LinkedHashMap<String, CandidateAudio>()
        val seenPaths = HashSet<String>()
        var mediaStoreCount = 0
        var filesQueryCount = 0
        var directScanCount = 0
        var volumeCount = 1
        var errorMessage: String? = null

        val coversDir = File(filesDir, "covers").apply { mkdirs() }

        // --- SOURCE A: All MediaStore.Audio.Media volumes (internal + SD cards) ---
        val audioUris = mutableListOf<Uri>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            try {
                val volumes = MediaStore.getExternalVolumeNames(this)
                volumeCount = volumes.size.coerceAtLeast(1)
                for (vol in volumes) {
                    audioUris.add(MediaStore.Audio.Media.getContentUri(vol))
                }
            } catch (_: Exception) {
                audioUris.add(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI)
            }
        } else {
            audioUris.add(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI)
        }

        val audioProjection = mutableListOf(
            MediaStore.Audio.Media._ID,
            MediaStore.Audio.Media.TITLE,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.ALBUM,
            MediaStore.Audio.Media.ALBUM_ID,
            MediaStore.Audio.Media.DURATION,
            MediaStore.Audio.Media.DISPLAY_NAME,
            MediaStore.Audio.Media.SIZE,
            MediaStore.Audio.Media.DATE_ADDED,
            MediaStore.Audio.Media.MIME_TYPE,
            MediaStore.Audio.Media.IS_RINGTONE,
            MediaStore.Audio.Media.IS_ALARM,
            MediaStore.Audio.Media.IS_NOTIFICATION
        ).apply {
            add(MediaStore.Audio.Media.DATA)
        }.toTypedArray()

        for (uri in audioUris) {
            try {
                contentResolver.query(
                    uri,
                    audioProjection,
                    null,
                    null,
                    "${MediaStore.Audio.Media.DATE_ADDED} DESC"
                )?.use { cursor ->
                    val idCol = cursor.getColumnIndex(MediaStore.Audio.Media._ID)
                    val titleCol = cursor.getColumnIndex(MediaStore.Audio.Media.TITLE)
                    val artistCol = cursor.getColumnIndex(MediaStore.Audio.Media.ARTIST)
                    val albumCol = cursor.getColumnIndex(MediaStore.Audio.Media.ALBUM)
                    val albumIdCol = cursor.getColumnIndex(MediaStore.Audio.Media.ALBUM_ID)
                    val durCol = cursor.getColumnIndex(MediaStore.Audio.Media.DURATION)
                    val nameCol = cursor.getColumnIndex(MediaStore.Audio.Media.DISPLAY_NAME)
                    val sizeCol = cursor.getColumnIndex(MediaStore.Audio.Media.SIZE)
                    val addedCol = cursor.getColumnIndex(MediaStore.Audio.Media.DATE_ADDED)
                    val mimeCol = cursor.getColumnIndex(MediaStore.Audio.Media.MIME_TYPE)
                    val ringCol = cursor.getColumnIndex(MediaStore.Audio.Media.IS_RINGTONE)
                    val alarmCol = cursor.getColumnIndex(MediaStore.Audio.Media.IS_ALARM)
                    val notifCol = cursor.getColumnIndex(MediaStore.Audio.Media.IS_NOTIFICATION)
                    val dataCol = cursor.getColumnIndex(MediaStore.Audio.Media.DATA)

                    while (cursor.moveToNext()) {
                        if (idCol < 0) continue
                        val isRing = if (ringCol >= 0) cursor.getInt(ringCol) != 0 else false
                        val isAlarm = if (alarmCol >= 0) cursor.getInt(alarmCol) != 0 else false
                        val isNotif = if (notifCol >= 0) cursor.getInt(notifCol) != 0 else false
                        if (isRing || isAlarm || isNotif) continue

                        val dataPath = if (dataCol >= 0) cursor.getString(dataCol) else null
                        if (!dataPath.isNullOrBlank() && isExcludedPath(dataPath)) continue

                        val durMs = if (durCol >= 0 && !cursor.isNull(durCol)) cursor.getLong(durCol).coerceAtLeast(0L) else 0L
                        // Keep songs >= 5s OR unindexed duration (0) so we never drop valid files!
                        if (durMs in 1..4999) continue

                        val mediaId = cursor.getLong(idCol)
                        val contentUri = ContentUris.withAppendedId(uri, mediaId).toString()
                        val displayName = (if (nameCol >= 0) cursor.getString(nameCol) else null)?.trim()
                            ?: dataPath?.substringAfterLast('/')
                            ?: "Track_$mediaId.mp3"
                        val sizeBytes = if (sizeCol >= 0 && !cursor.isNull(sizeCol)) cursor.getLong(sizeCol).coerceAtLeast(0L) else 0L
                        val mimeType = (if (mimeCol >= 0) cursor.getString(mimeCol) else null)?.trim().orEmpty()

                        if (sizeBytes in 1..16000) continue // skip tiny system clicks/beeps
                        if (!isAudioFile(displayName, mimeType)) continue

                        val pathKey = dataPath?.lowercase(Locale.ROOT) ?: contentUri
                        if (!seenPaths.add(pathKey)) continue

                        candidates[contentUri] = CandidateAudio(
                            idKey = "local_$mediaId",
                            contentUri = contentUri,
                            filePath = dataPath,
                            displayName = displayName,
                            title = (if (titleCol >= 0) cursor.getString(titleCol) else null)?.trim().orEmpty(),
                            artist = (if (artistCol >= 0) cursor.getString(artistCol) else null)?.trim().orEmpty(),
                            album = (if (albumCol >= 0) cursor.getString(albumCol) else null)?.trim().orEmpty(),
                            albumId = if (albumIdCol >= 0 && !cursor.isNull(albumIdCol)) cursor.getLong(albumIdCol) else -1L,
                            durationMs = durMs,
                            sizeBytes = sizeBytes,
                            dateAddedSec = if (addedCol >= 0 && !cursor.isNull(addedCol)) cursor.getLong(addedCol) else (System.currentTimeMillis() / 1000L),
                            mimeType = mimeType,
                            source = "mediastore"
                        )
                        mediaStoreCount++
                    }
                }
            } catch (e: Exception) {
                errorMessage = e.message
            }
        }

        // --- SOURCE B: MediaStore.Files sweep (catches Telegram / Download / OPUS / FLAC tagged as generic file) ---
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            try {
                val filesUri = MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL)
                val filesProj = arrayOf(
                    MediaStore.Files.FileColumns._ID,
                    MediaStore.Files.FileColumns.DISPLAY_NAME,
                    MediaStore.Files.FileColumns.MIME_TYPE,
                    MediaStore.Files.FileColumns.SIZE,
                    MediaStore.Files.FileColumns.DATE_ADDED,
                    MediaStore.Files.FileColumns.DATA
                )
                contentResolver.query(
                    filesUri,
                    filesProj,
                    "${MediaStore.Files.FileColumns.MIME_TYPE} LIKE 'audio/%' OR " +
                        "${MediaStore.Files.FileColumns.DISPLAY_NAME} LIKE '%.mp3' OR " +
                        "${MediaStore.Files.FileColumns.DISPLAY_NAME} LIKE '%.m4a' OR " +
                        "${MediaStore.Files.FileColumns.DISPLAY_NAME} LIKE '%.flac' OR " +
                        "${MediaStore.Files.FileColumns.DISPLAY_NAME} LIKE '%.wav' OR " +
                        "${MediaStore.Files.FileColumns.DISPLAY_NAME} LIKE '%.ogg' OR " +
                        "${MediaStore.Files.FileColumns.DISPLAY_NAME} LIKE '%.opus' OR " +
                        "${MediaStore.Files.FileColumns.DISPLAY_NAME} LIKE '%.aac'",
                    null,
                    "${MediaStore.Files.FileColumns.DATE_ADDED} DESC"
                )?.use { cursor ->
                    val idCol = cursor.getColumnIndex(MediaStore.Files.FileColumns._ID)
                    val nameCol = cursor.getColumnIndex(MediaStore.Files.FileColumns.DISPLAY_NAME)
                    val mimeCol = cursor.getColumnIndex(MediaStore.Files.FileColumns.MIME_TYPE)
                    val sizeCol = cursor.getColumnIndex(MediaStore.Files.FileColumns.SIZE)
                    val addedCol = cursor.getColumnIndex(MediaStore.Files.FileColumns.DATE_ADDED)
                    val dataCol = cursor.getColumnIndex(MediaStore.Files.FileColumns.DATA)

                    while (cursor.moveToNext()) {
                        if (idCol < 0) continue
                        val dataPath = if (dataCol >= 0) cursor.getString(dataCol) else null
                        if (!dataPath.isNullOrBlank() && isExcludedPath(dataPath)) continue

                        val displayName = (if (nameCol >= 0) cursor.getString(nameCol) else null)?.trim()
                            ?: dataPath?.substringAfterLast('/')
                            ?: continue
                        val mimeType = (if (mimeCol >= 0) cursor.getString(mimeCol) else null)?.trim().orEmpty()
                        val sizeBytes = if (sizeCol >= 0 && !cursor.isNull(sizeCol)) cursor.getLong(sizeCol).coerceAtLeast(0L) else 0L
                        if (sizeBytes in 1..20000) continue
                        if (!isAudioFile(displayName, mimeType)) continue

                        val fileId = cursor.getLong(idCol)
                        val contentUri = ContentUris.withAppendedId(filesUri, fileId).toString()
                        val pathKey = dataPath?.lowercase(Locale.ROOT) ?: contentUri
                        if (!seenPaths.add(pathKey)) continue

                        candidates[contentUri] = CandidateAudio(
                            idKey = "file_$fileId",
                            contentUri = contentUri,
                            filePath = dataPath,
                            displayName = displayName,
                            title = "",
                            artist = "",
                            album = "",
                            albumId = -1L,
                            durationMs = 0L,
                            sizeBytes = sizeBytes,
                            dateAddedSec = if (addedCol >= 0 && !cursor.isNull(addedCol)) cursor.getLong(addedCol) else (System.currentTimeMillis() / 1000L),
                            mimeType = mimeType,
                            source = "files"
                        )
                        filesQueryCount++
                    }
                }
            } catch (_: Exception) {
            }
        }

        // --- SOURCE C: Direct Filesystem Scan across popular user folders (unindexed USB/Telegram/Download files) ---
        val unindexedPaths = mutableListOf<String>()
        try {
            val root = Environment.getExternalStorageDirectory()
            val folders = listOf(
                File(root, "Music"),
                File(root, "Download"),
                File(root, "Downloads"),
                File(root, "Audio"),
                File(root, "Telegram"),
                File(root, "Telegram/Telegram Audio"),
                File(root, "Android/media/org.telegram.messenger/Telegram/Telegram Audio"),
                File(root, "WhatsApp/Media/WhatsApp Audio"),
                File(root, "Podcasts"),
                File(root, "SHAREit/audios"),
                File(root, "Zapya/Audio"),
                File(root, "Samsung/Music")
            )
            for (folder in folders) {
                if (!folder.exists() || !folder.canRead()) continue
                walkAudioFolder(folder, 0, 4) { file ->
                    val path = file.absolutePath
                    if (isExcludedPath(path)) return@walkAudioFolder
                    val pathKey = path.lowercase(Locale.ROOT)
                    if (!seenPaths.add(pathKey)) return@walkAudioFolder
                    if (file.length() < 20000L) return@walkAudioFolder

                    val idKey = "disk_${pathKey.hashCode().toUInt()}"
                    candidates[path] = CandidateAudio(
                        idKey = idKey,
                        contentUri = path,
                        filePath = path,
                        displayName = file.name,
                        title = "",
                        artist = "",
                        album = file.parentFile?.name ?: "Downloads",
                        albumId = -1L,
                        durationMs = 0L,
                        sizeBytes = file.length(),
                        dateAddedSec = file.lastModified() / 1000L,
                        mimeType = "",
                        source = "disk"
                    )
                    unindexedPaths.add(path)
                    directScanCount++
                }
            }
        } catch (_: Exception) {
        }

        if (unindexedPaths.isNotEmpty()) {
            try {
                MediaScannerConnection.scanFile(
                    this,
                    unindexedPaths.take(150).toTypedArray(),
                    null,
                    null
                )
            } catch (_: Exception) {
            }
        }

        // --- Build tracks + fast dedupe + instant album-art cache ---
        val tracks = mutableListOf<Map<String, Any?>>()
        val blockedDuplicates = mutableListOf<Map<String, Any?>>()
        val seenHashes = mutableMapOf<String, String>()
        val seenSignatures = mutableMapOf<String, String>()
        val enrichmentQueue = mutableListOf<Triple<String, String, String?>>() // (idKey, contentUri, filePath)
        var extractedCovers = 0

        for (c in candidates.values) {
            val parsed = parseFilename(c.displayName)
            var title = cleanTag(c.title)
            var artist = cleanTag(c.artist)
            var album = cleanTag(c.album)
            if (title.isBlank()) title = parsed.second
            if (artist.isBlank()) artist = parsed.first
            if (album.isBlank()) album = inferAlbumFromPath(c.filePath)
            val genre = inferGenre(artist, title, c.displayName)

            val contentHash = computeFastHash(c.contentUri, c.filePath, c.sizeBytes)
            val signature = buildCanonicalSignature(title, artist, c.durationMs)
            val meaningfulMeta = title.length >= 3 &&
                !title.equals("unknown", true) &&
                !title.equals("untitled", true) &&
                !artist.equals("unknown artist", true) &&
                c.durationMs >= 10000L

            if (strictDupe) {
                val hashMatch = if (contentHash.isNotEmpty()) seenHashes[contentHash] else null
                val sigMatch = if (meaningfulMeta) seenSignatures[signature] else null
                if (hashMatch != null || sigMatch != null) {
                    blockedDuplicates.add(
                        mapOf(
                            "id" to "dup_${c.idKey}",
                            "title" to title,
                            "artist" to artist,
                            "reasonKey" to if (hashMatch != null) "hash_match" else "meta_match",
                            "matchedTitle" to (hashMatch ?: sigMatch ?: title),
                            "fingerprint" to (contentHash.ifEmpty { signature }).take(12).uppercase(Locale.US),
                            "detectedAtMs" to System.currentTimeMillis()
                        )
                    )
                    continue
                }
            }

            if (contentHash.isNotEmpty()) seenHashes[contentHash] = title
            if (meaningfulMeta) seenSignatures[signature] = title

            // Instant check for already-cached cover file
            val cachedArtFile = File(coversDir, "${c.idKey}.jpg")
            var coverPath: String? = if (cachedArtFile.exists() && cachedArtFile.length() > 500) {
                extractedCovers++
                cachedArtFile.absolutePath
            } else {
                null
            }

            if (coverPath == null || c.durationMs == 0L || c.artist.isBlank()) {
                enrichmentQueue.add(Triple(c.idKey, c.contentUri, c.filePath))
            }

            val ext = c.displayName.substringAfterLast('.', "").uppercase(Locale.US)
            val formatBadge = when {
                c.mimeType.contains("flac", true) || ext == "FLAC" -> "FLAC"
                c.mimeType.contains("wav", true) || ext == "WAV" -> "WAV"
                c.mimeType.contains("ogg", true) || c.mimeType.contains("opus", true) || ext == "OPUS" || ext == "OGG" -> "OPUS"
                c.mimeType.contains("mp4", true) || ext == "M4A" || ext == "AAC" -> "AAC"
                else -> "MP3"
            }

            val quality = if (formatBadge == "FLAC" || formatBadge == "WAV") {
                "$formatBadge · Hi-Res"
            } else {
                "$formatBadge · Local"
            }

            val fp = (contentHash.ifEmpty { "${c.idKey}_${c.sizeBytes}" }).take(12).uppercase(Locale.US)
            tracks.add(
                mapOf(
                    "id" to c.idKey,
                    "title" to title,
                    "artist" to artist,
                    "album" to album,
                    "genre" to genre,
                    "durationMs" to c.durationMs,
                    "contentUri" to c.contentUri,
                    "coverFilePath" to coverPath,
                    "addedAtMs" to (c.dateAddedSec * 1000L),
                    "sizeBytes" to c.sizeBytes,
                    "qualityBadge" to quality,
                    "fingerprint" to fp,
                    "isLocal" to true
                )
            )
        }

        // Launch non-blocking Phase 2 metadata & embedded cover extraction (first 60 tracks per scan!)
        if (enrichmentQueue.isNotEmpty()) {
            val batch = enrichmentQueue.take(60)
            coverExecutor.execute {
                for ((idKey, uriStr, filePath) in batch) {
                    enrichSingleTrack(coversDir, idKey, uriStr, filePath)
                }
            }
        }

        return mapOf(
            "permissionGranted" to true,
            "tracks" to tracks,
            "blockedDuplicates" to blockedDuplicates,
            "extractedCovers" to extractedCovers,
            "mediaStoreCount" to mediaStoreCount,
            "filesQueryCount" to filesQueryCount,
            "directScanCount" to directScanCount,
            "volumeCount" to volumeCount,
            "androidSdk" to Build.VERSION.SDK_INT,
            "errorMessage" to errorMessage,
            "scanTimestamp" to System.currentTimeMillis()
        )
    }

    private fun enrichSingleTrack(
        coversDir: File,
        idKey: String,
        contentUriStr: String,
        filePath: String?
    ) {
        val retriever = MediaMetadataRetriever()
        try {
            if (!filePath.isNullOrBlank() && File(filePath).canRead()) {
                retriever.setDataSource(filePath)
            } else if (contentUriStr.startsWith("content://")) {
                retriever.setDataSource(this, Uri.parse(contentUriStr))
            } else {
                retriever.setDataSource(contentUriStr)
            }

            val updates = mutableMapOf<String, Any?>(
                "type" to "track_enriched",
                "id" to idKey
            )
            var changed = false

            val dur = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull() ?: 0L
            if (dur > 0) {
                updates["durationMs"] = dur
                changed = true
            }
            val title = cleanTag(retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_TITLE).orEmpty())
            if (title.isNotBlank()) {
                updates["title"] = title
                changed = true
            }
            val artist = cleanTag(retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_ARTIST).orEmpty())
            if (artist.isNotBlank()) {
                updates["artist"] = artist
                changed = true
            }
            val album = cleanTag(retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_ALBUM).orEmpty())
            if (album.isNotBlank()) {
                updates["album"] = album
                changed = true
            }
            val genre = cleanTag(retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_GENRE).orEmpty())
            if (genre.isNotBlank()) {
                updates["genre"] = genre
                changed = true
            }

            val artFile = File(coversDir, "$idKey.jpg")
            if (!artFile.exists()) {
                val artBytes = retriever.embeddedPicture
                if (artBytes != null && artBytes.isNotEmpty()) {
                    FileOutputStream(artFile).use { it.write(artBytes) }
                    updates["coverFilePath"] = artFile.absolutePath
                    changed = true
                }
            } else {
                updates["coverFilePath"] = artFile.absolutePath
            }

            if (changed) {
                emitEvent(updates)
            }
        } catch (_: Exception) {
        } finally {
            try {
                retriever.release()
            } catch (_: Exception) {
            }
        }
    }

    private fun walkAudioFolder(dir: File, depth: Int, maxDepth: Int, onFile: (File) -> Unit) {
        if (depth > maxDepth) return
        val items = try {
            dir.listFiles()
        } catch (_: Exception) {
            null
        } ?: return
        for (f in items) {
            if (f.name.startsWith(".")) continue
            if (f.isDirectory) {
                walkAudioFolder(f, depth + 1, maxDepth, onFile)
            } else {
                val ext = f.extension.lowercase(Locale.US)
                if (ext in AUDIO_EXTENSIONS) {
                    onFile(f)
                }
            }
        }
    }

    private fun isAudioFile(displayName: String, mimeType: String): Boolean {
        val ext = displayName.substringAfterLast('.', "").lowercase(Locale.US)
        if (ext in AUDIO_EXTENSIONS) return true
        return mimeType.startsWith("audio/", true)
    }

    private fun isExcludedPath(path: String): Boolean {
        val low = path.lowercase(Locale.ROOT)
        return EXCLUDED_PATH_KEYWORDS.any { low.contains(it) }
    }

    private fun cleanTag(raw: String): String {
        val t = raw.trim()
        if (t.equals("<unknown>", true) || t.equals("unknown", true)) return ""
        return t
    }

    private fun inferAlbumFromPath(path: String?): String {
        if (path.isNullOrBlank()) return "Single"
        val parent = File(path).parentFile?.name?.trim().orEmpty()
        return if (parent.isBlank() || parent.equals("0", true)) "Single" else parent
    }

    private fun parseFilename(displayName: String): Pair<String, String> {
        val base = displayName
            .substringBeforeLast('.')
            .replace(Regex("\\s*\\((official|audio|video|lyrics|320|128|hq|hd|music).*?\\)", RegexOption.IGNORE_CASE), "")
            .replace(Regex("\\s*\\[(official|audio|video|lyrics|320|128|hq|hd|music).*?]", RegexOption.IGNORE_CASE), "")
            .replace('_', ' ')
            .replace(Regex("\\s+"), " ")
            .trim()
        val parts = base.split(Regex("\\s[-–—]\\s"), limit = 2)
        return if (parts.size == 2 && parts[0].isNotBlank() && parts[1].isNotBlank()) {
            Pair(parts[0].trim(), parts[1].trim())
        } else {
            Pair("Unknown Artist", base.ifBlank { "Untitled Track" })
        }
    }

    private fun inferGenre(artist: String, title: String, fileName: String): String {
        val combined = "$artist $title $fileName".lowercase(Locale.US)
        return when {
            combined.contains("ambient") || combined.contains("sleep") || combined.contains("calm") -> "Ambient"
            combined.contains("remix") || combined.contains("club") || combined.contains("dj") || combined.contains("edm") -> "Electronic"
            combined.contains("synth") || combined.contains("vapor") || combined.contains("retro") -> "Synthwave"
            combined.contains("piano") || combined.contains("violin") || combined.contains("tar") || combined.contains("setar") -> "Classical"
            combined.contains("rock") || combined.contains("guitar") -> "Post-Rock"
            combined.contains("jazz") || combined.contains("lo-fi") || combined.contains("lofi") -> "Lo-Fi"
            else -> "Pop"
        }
    }

    private fun normalizeText(input: String): String {
        return input
            .lowercase(Locale.ROOT)
            .replace(Regex("[\\u064B-\\u065F\\u200C\\u200E\\u200F]"), "")
            .replace("ي", "ی")
            .replace("ك", "ک")
            .replace(Regex("[^\\p{L}\\p{N}]"), "")
    }

    private fun buildCanonicalSignature(title: String, artist: String, durationMs: Long): String {
        val bucketSec = (durationMs / 3000L) * 3L
        return "${normalizeText(artist)}|${normalizeText(title)}|$bucketSec"
    }

    private fun computeFastHash(uriStr: String, filePath: String?, sizeBytes: Long): String {
        return try {
            val md = MessageDigest.getInstance("SHA-256")
            md.update(sizeBytes.toString().toByteArray())
            val stream = if (!filePath.isNullOrBlank() && File(filePath).canRead()) {
                File(filePath).inputStream()
            } else if (uriStr.startsWith("content://")) {
                contentResolver.openInputStream(Uri.parse(uriStr))
            } else {
                null
            }
            stream?.use { s ->
                val buf = ByteArray(16 * 1024)
                val read = s.read(buf)
                if (read > 0) md.update(buf, 0, read)
            } ?: return ""
            md.digest().joinToString("") { "%02x".format(it) }
        } catch (_: Exception) {
            ""
        }
    }

    private fun playSource(
        contentUri: String?,
        assetPath: String?,
        looping: Boolean,
        startPosMs: Int,
        result: MethodChannel.Result
    ) {
        val key = contentUri ?: assetPath ?: ""
        try {
            requestAudioFocus()
            if (currentSourceKey == key && mediaPlayer != null) {
                mediaPlayer?.let {
                    if (startPosMs > 0 && kotlin.math.abs(it.currentPosition - startPosMs) > 1500) {
                        it.seekTo(startPosMs)
                    }
                    it.isLooping = looping
                    it.start()
                    startProgressTicker()
                }
                result.success(true)
                return
            }

            releasePlayer()
            val mp = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build()
                )
                isLooping = looping
                setVolume(volumeLevel, volumeLevel)
                setOnCompletionListener {
                    if (!it.isLooping) {
                        mainHandler.removeCallbacks(progressRunnable)
                        emitEvent(
                            mapOf(
                                "type" to "playback",
                                "positionMs" to it.duration.coerceAtLeast(0),
                                "durationMs" to it.duration.coerceAtLeast(0),
                                "isPlaying" to false,
                                "completed" to true
                            )
                        )
                    }
                }
                setOnErrorListener { _, _, _ ->
                    mainHandler.removeCallbacks(progressRunnable)
                    true
                }
            }

            if (!contentUri.isNullOrBlank()) {
                if (contentUri.startsWith("/")) {
                    mp.setDataSource(contentUri)
                } else {
                    mp.setDataSource(this, Uri.parse(contentUri))
                }
            } else if (!assetPath.isNullOrBlank()) {
                val afd = assets.openFd("flutter_assets/$assetPath")
                mp.setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                afd.close()
            } else {
                result.success(false)
                return
            }

            mp.prepareAsync()
            mp.setOnPreparedListener { readyMp ->
                if (startPosMs > 0) readyMp.seekTo(startPosMs)
                readyMp.start()
                startProgressTicker()
                emitEvent(
                    mapOf(
                        "type" to "playback",
                        "positionMs" to readyMp.currentPosition,
                        "durationMs" to readyMp.duration.coerceAtLeast(0),
                        "isPlaying" to true,
                        "completed" to false
                    )
                )
            }
            mediaPlayer = mp
            currentSourceKey = key
            result.success(true)
        } catch (_: Exception) {
            result.success(false)
        }
    }

    private fun startProgressTicker() {
        mainHandler.removeCallbacks(progressRunnable)
        mainHandler.post(progressRunnable)
    }

    private fun requestAudioFocus() {
        val am = audioManager ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            if (focusRequest == null) {
                focusRequest = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                    .setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_MEDIA)
                            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                            .build()
                    )
                    .build()
            }
            am.requestAudioFocus(focusRequest!!)
        }
    }

    private fun releasePlayer() {
        mainHandler.removeCallbacks(progressRunnable)
        try {
            mediaPlayer?.stop()
        } catch (_: Exception) {
        }
        try {
            mediaPlayer?.release()
        } catch (_: Exception) {
        }
        mediaPlayer = null
        currentSourceKey = null
    }

    private fun emitEvent(payload: Map<String, Any?>) {
        mainHandler.post { eventSink?.success(payload) }
    }

    override fun onDestroy() {
        if (instance === this) instance = null
        releasePlayer()
        mediaChangeDebouncer?.let { mainHandler.removeCallbacks(it) }
        notificationManager?.cancel(NOTIF_ID)
        mediaObserver?.let {
            try {
                contentResolver.unregisterContentObserver(it)
            } catch (_: Exception) {
            }
        }
        ioExecutor.shutdownNow()
        coverExecutor.shutdownNow()
        super.onDestroy()
    }
}
