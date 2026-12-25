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
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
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

    private var eventSink: EventChannel.EventSink? = null
    private var pendingPermResult: MethodChannel.Result? = null
    private var mediaObserver: ContentObserver? = null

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
                    "scanDeviceAudio" -> {
                        if (!hasAudioPermission()) {
                            result.success(
                                mapOf(
                                    "permissionGranted" to false,
                                    "tracks" to emptyList<Map<String, Any?>>(),
                                    "blockedDuplicates" to emptyList<Map<String, Any?>>(),
                                    "extractedCovers" to 0,
                                    "scanTimestamp" to System.currentTimeMillis()
                                )
                            )
                        } else {
                            ioExecutor.execute {
                                val scan = performSmartDeviceScan()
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
                        } catch (e: Exception) {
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
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                    "seekTo" -> {
                        val posMs = call.argument<Int>("positionMs") ?: 0
                        try {
                            mediaPlayer?.seekTo(posMs.coerceAtLeast(0))
                            result.success(true)
                        } catch (e: Exception) {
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

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                builder.setStyle(
                    Notification.MediaStyle().setShowActionsInCompactView(0, 1, 2)
                )
            }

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
                setRequestProperty("User-Agent", "SonaMusicPlayer/1.1.0")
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
                emitEvent(
                    mapOf(
                        "type" to "media_changed",
                        "uri" to (uri?.toString() ?: ""),
                        "timestamp" to System.currentTimeMillis()
                    )
                )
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

    private fun performSmartDeviceScan(): Map<String, Any?> {
        val tracks = mutableListOf<Map<String, Any?>>()
        val blockedDuplicates = mutableListOf<Map<String, Any?>>()
        val seenHashes = mutableMapOf<String, String>()
        val seenSignatures = mutableMapOf<String, String>()
        var extractedCovers = 0

        val coversDir = File(filesDir, "covers").apply { mkdirs() }
        val projection = arrayOf(
            MediaStore.Audio.Media._ID,
            MediaStore.Audio.Media.TITLE,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.ALBUM,
            MediaStore.Audio.Media.DURATION,
            MediaStore.Audio.Media.DISPLAY_NAME,
            MediaStore.Audio.Media.SIZE,
            MediaStore.Audio.Media.DATE_ADDED,
            MediaStore.Audio.Media.MIME_TYPE
        )
        val selection = "${MediaStore.Audio.Media.IS_MUSIC} != 0 AND ${MediaStore.Audio.Media.DURATION} >= 15000"
        val sortOrder = "${MediaStore.Audio.Media.DATE_ADDED} DESC"

        try {
            contentResolver.query(
                MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                projection,
                selection,
                null,
                sortOrder
            )?.use { cursor ->
                val idCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
                val titleCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.TITLE)
                val artistCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.ARTIST)
                val albumCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.ALBUM)
                val durCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.DURATION)
                val nameCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.DISPLAY_NAME)
                val sizeCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.SIZE)
                val addedCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.DATE_ADDED)
                val mimeCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.MIME_TYPE)

                while (cursor.moveToNext()) {
                    val mediaId = cursor.getLong(idCol)
                    val contentUri = ContentUris.withAppendedId(
                        MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                        mediaId
                    )
                    var title = cursor.getString(titleCol)?.trim().orEmpty()
                    var artist = cursor.getString(artistCol)?.trim().orEmpty()
                    var album = cursor.getString(albumCol)?.trim().orEmpty()
                    val durationMs = cursor.getLong(durCol).coerceAtLeast(0L)
                    val displayName = cursor.getString(nameCol)?.trim().orEmpty()
                    val sizeBytes = cursor.getLong(sizeCol).coerceAtLeast(0L)
                    val dateAddedSec = cursor.getLong(addedCol).coerceAtLeast(0L)
                    val mimeType = cursor.getString(mimeCol)?.trim().orEmpty()

                    var genre = ""
                    var bitrateKbps = 0
                    var coverPath: String? = null

                    val retriever = MediaMetadataRetriever()
                    try {
                        retriever.setDataSource(this, contentUri)
                        if (title.isBlank() || title.equals("<unknown>", ignoreCase = true)) {
                            title = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_TITLE)?.trim().orEmpty()
                        }
                        if (artist.isBlank() || artist.equals("<unknown>", ignoreCase = true)) {
                            artist = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_ARTIST)?.trim().orEmpty()
                        }
                        if (album.isBlank() || album.equals("<unknown>", ignoreCase = true)) {
                            album = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_ALBUM)?.trim().orEmpty()
                        }
                        genre = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_GENRE)?.trim().orEmpty()
                        bitrateKbps = (retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_BITRATE)?.toIntOrNull() ?: 0) / 1000

                        val artBytes = retriever.embeddedPicture
                        if (artBytes != null && artBytes.isNotEmpty()) {
                            val artFile = File(coversDir, "cover_$mediaId.jpg")
                            if (!artFile.exists()) {
                                FileOutputStream(artFile).use { it.write(artBytes) }
                            }
                            coverPath = artFile.absolutePath
                            extractedCovers += 1
                        }
                    } catch (_: Exception) {
                    } finally {
                        try {
                            retriever.release()
                        } catch (_: Exception) {
                        }
                    }

                    val parsed = parseFilename(displayName)
                    if (title.isBlank() || title.equals("<unknown>", ignoreCase = true)) {
                        title = parsed.second
                    }
                    if (artist.isBlank() || artist.equals("<unknown>", ignoreCase = true)) {
                        artist = parsed.first
                    }
                    if (album.isBlank() || album.equals("<unknown>", ignoreCase = true)) {
                        album = "Single"
                    }
                    if (genre.isBlank()) {
                        genre = inferGenre(artist, title, displayName)
                    }

                    val contentHash = computePartialSha256(contentUri, sizeBytes)
                    val signature = buildCanonicalSignature(title, artist, durationMs)

                    val hashMatch = if (contentHash.isNotEmpty()) seenHashes[contentHash] else null
                    val sigMatch = seenSignatures[signature]
                    if (hashMatch != null || sigMatch != null) {
                        blockedDuplicates.add(
                            mapOf(
                                "id" to "dup_$mediaId",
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

                    if (contentHash.isNotEmpty()) seenHashes[contentHash] = title
                    seenSignatures[signature] = title

                    val formatBadge = when {
                        mimeType.contains("flac", true) || displayName.endsWith(".flac", true) -> "FLAC"
                        mimeType.contains("wav", true) || displayName.endsWith(".wav", true) -> "WAV"
                        mimeType.contains("ogg", true) || mimeType.contains("opus", true) -> "OPUS"
                        mimeType.contains("mp4", true) || displayName.endsWith(".m4a", true) -> "AAC"
                        else -> "MP3"
                    }
                    val quality = if (formatBadge == "FLAC" || formatBadge == "WAV" || bitrateKbps >= 320) {
                        "$formatBadge · ${if (bitrateKbps > 0) "${bitrateKbps}k" else "Hi-Res"}"
                    } else {
                        "$formatBadge · ${if (bitrateKbps > 0) "${bitrateKbps}k" else "HQ"}"
                    }

                    tracks.add(
                        mapOf(
                            "id" to "local_$mediaId",
                            "title" to title,
                            "artist" to artist,
                            "album" to album,
                            "genre" to genre,
                            "durationMs" to durationMs,
                            "contentUri" to contentUri.toString(),
                            "coverFilePath" to coverPath,
                            "addedAtMs" to (dateAddedSec * 1000L),
                            "sizeBytes" to sizeBytes,
                            "qualityBadge" to quality,
                            "fingerprint" to (contentHash.ifEmpty { signature }).take(12).uppercase(Locale.US),
                            "isLocal" to true
                        )
                    )
                }
            }
        } catch (_: Exception) {
        }

        return mapOf(
            "permissionGranted" to true,
            "tracks" to tracks,
            "blockedDuplicates" to blockedDuplicates,
            "extractedCovers" to extractedCovers,
            "scanTimestamp" to System.currentTimeMillis()
        )
    }

    private fun parseFilename(displayName: String): Pair<String, String> {
        val base = displayName
            .substringBeforeLast('.')
            .replace(Regex("\\s*\\((official|audio|video|lyrics|320|128|hq|hd).*?\\)", RegexOption.IGNORE_CASE), "")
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

    private fun computePartialSha256(uri: Uri, sizeBytes: Long): String {
        return try {
            val md = MessageDigest.getInstance("SHA-256")
            md.update(sizeBytes.toString().toByteArray())
            contentResolver.openInputStream(uri)?.use { stream ->
                val buf = ByteArray(16 * 1024)
                val read = stream.read(buf)
                if (read > 0) md.update(buf, 0, read)
            }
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
                    if (startPosMs > 0) it.seekTo(startPosMs)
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
                mp.setDataSource(this, Uri.parse(contentUri))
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
        notificationManager?.cancel(NOTIF_ID)
        mediaObserver?.let {
            try {
                contentResolver.unregisterContentObserver(it)
            } catch (_: Exception) {
            }
        }
        ioExecutor.shutdownNow()
        super.onDestroy()
    }
}
