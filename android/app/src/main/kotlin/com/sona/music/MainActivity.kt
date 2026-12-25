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
import android.media.MediaMetadata
import android.media.MediaMetadataRetriever
import android.media.MediaPlayer
import android.media.MediaScannerConnection
import android.media.session.MediaSession
import android.media.session.PlaybackState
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
import org.json.JSONArray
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
        private const val METHOD_CHANNEL = "com.sona.music/engine"
        private const val EVENT_CHANNEL = "com.sona.music/events"
        private const val REQ_AUDIO_PERMISSION = 4102
        private const val REQ_STARTUP_PERMISSIONS = 4103
        private const val REQ_NOTIF_PERMISSION = 4104
        private const val NOTIF_CHANNEL_ID = "sona_media_hyperos_v3"
        private const val NOTIF_ID = 7072

        private val AUDIO_EXTENSIONS = setOf(
            "mp3", "m4a", "aac", "flac", "wav", "ogg", "opus", "wma", "amr", "m4b", "aiff", "alac"
        )
        private val EXCLUDED_PATH_KEYWORDS = listOf(
            "/ringtones/", "/notifications/", "/alarms/", "/android/data/",
            "/call_rec", "/callrecording", "/voice_notes/", "/audiobooks/system"
        )

        @Volatile
        private var instanceRef: java.lang.ref.WeakReference<MainActivity>? = null

        fun dispatchRemoteControl(cmd: String, seekMs: Long? = null) {
            val payload = mutableMapOf<String, Any?>(
                "type" to "remote_control",
                "command" to cmd
            )
            if (seekMs != null) payload["positionMs"] = seekMs.toInt()
            instanceRef?.get()?.emitEvent(payload)
        }
    }

    @Volatile
    private var isAlive: Boolean = true
    private val mainHandler = Handler(Looper.getMainLooper())
    private val ioExecutor = Executors.newSingleThreadExecutor()
    private val coverExecutor = Executors.newSingleThreadExecutor()

    private var eventSink: EventChannel.EventSink? = null
    private var pendingPermResult: MethodChannel.Result? = null
    private var pendingNotifResult: MethodChannel.Result? = null
    private var pendingStartupResult: MethodChannel.Result? = null
    private var mediaObserver: ContentObserver? = null
    private var mediaChangeDebouncer: Runnable? = null

    private var mediaPlayer: MediaPlayer? = null
    private var currentSourceKey: String? = null
    private var audioManager: AudioManager? = null
    private var focusRequest: AudioFocusRequest? = null
    private var volumeLevel: Float = 1.0f

    private var mediaSession: MediaSession? = null
    private var notificationManager: NotificationManager? = null
    private var notificationEnabled: Boolean = true
    private var lastTitle: String = "Sona"
    private var lastArtist: String = "سُنا"
    private var lastAlbum: String = "Sona Audio"
    private var lastDurationMs: Long = 0L
    private var lastPositionMs: Long = 0L
    private var lastAccentColor: Int = Color.parseColor("#6D439B")
    private var lastCoverPath: String? = null
    private var lastCoverAsset: String? = null
    private var lastPlaying: Boolean = false
    private var lastCoverBitmap: Bitmap? = null

    private val progressRunnable = object : Runnable {
        override fun run() {
            val mp = mediaPlayer
            if (mp != null && mp.isPlaying) {
                val pos = mp.currentPosition.toLong()
                val dur = mp.duration.coerceAtLeast(0).toLong()
                lastPositionMs = pos
                if (dur > 0) lastDurationMs = dur
                updateMediaSessionPlaybackState(true, pos)
                emitEvent(
                    mapOf(
                        "type" to "playback",
                        "positionMs" to pos.toInt(),
                        "durationMs" to dur.toInt(),
                        "isPlaying" to true,
                        "completed" to false
                    )
                )
                mainHandler.postDelayed(this, 350L)
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        isAlive = true
        instanceRef = java.lang.ref.WeakReference(this)
        try {
            WindowCompat.setDecorFitsSystemWindows(window, false)
            @Suppress("DEPRECATION")
            window.statusBarColor = Color.TRANSPARENT
            @Suppress("DEPRECATION")
            window.navigationBarColor = Color.TRANSPARENT
        } catch (_: Throwable) {
        }
        audioManager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager
        notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
        initMediaSession()
        SonaPlaybackService.ensureChannel(this)
        registerMediaObserver()
    }

    private fun initMediaSession() {
        try {
            mediaSession = MediaSession(this, "SonaMediaSession").apply {
                setCallback(object : MediaSession.Callback() {
                    override fun onPlay() {
                        dispatchRemoteControl("play")
                    }

                    override fun onPause() {
                        dispatchRemoteControl("pause")
                    }

                    override fun onSkipToNext() {
                        dispatchRemoteControl("next")
                    }

                    override fun onSkipToPrevious() {
                        dispatchRemoteControl("prev")
                    }

                    override fun onSeekTo(pos: Long) {
                        val safe = pos.coerceAtLeast(0L)
                        lastPositionMs = safe
                        try {
                            mediaPlayer?.seekTo(safe.toInt())
                        } catch (_: Exception) {
                        }
                        updateMediaSessionPlaybackState(lastPlaying, safe)
                        dispatchRemoteControl("seek", safe)
                    }

                    override fun onStop() {
                        dispatchRemoteControl("pause")
                    }
                })
                isActive = true
            }
        } catch (_: Exception) {
        }
    }

    private fun updateMediaSessionMetadata(
        title: String,
        artist: String,
        album: String,
        durationMs: Long,
        coverBmp: Bitmap?
    ) {
        val session = mediaSession ?: return
        try {
            val builder = MediaMetadata.Builder()
                .putString(MediaMetadata.METADATA_KEY_TITLE, title)
                .putString(MediaMetadata.METADATA_KEY_ARTIST, artist)
                .putString(MediaMetadata.METADATA_KEY_ALBUM, album)
                .putString(MediaMetadata.METADATA_KEY_DISPLAY_TITLE, title)
                .putString(MediaMetadata.METADATA_KEY_DISPLAY_SUBTITLE, artist)
                .putString(MediaMetadata.METADATA_KEY_DISPLAY_DESCRIPTION, album)
                .putLong(MediaMetadata.METADATA_KEY_DURATION, durationMs.coerceAtLeast(0L))
            if (coverBmp != null) {
                builder.putBitmap(MediaMetadata.METADATA_KEY_ALBUM_ART, coverBmp)
                builder.putBitmap(MediaMetadata.METADATA_KEY_ART, coverBmp)
                builder.putBitmap(MediaMetadata.METADATA_KEY_DISPLAY_ICON, coverBmp)
            }
            session.setMetadata(builder.build())
        } catch (_: Exception) {
        }
    }

    private fun updateMediaSessionPlaybackState(isPlaying: Boolean, positionMs: Long) {
        val session = mediaSession ?: return
        try {
            val actions = PlaybackState.ACTION_PLAY or
                PlaybackState.ACTION_PAUSE or
                PlaybackState.ACTION_PLAY_PAUSE or
                PlaybackState.ACTION_SKIP_TO_NEXT or
                PlaybackState.ACTION_SKIP_TO_PREVIOUS or
                PlaybackState.ACTION_SEEK_TO or
                PlaybackState.ACTION_STOP
            val state = if (isPlaying) PlaybackState.STATE_PLAYING else PlaybackState.STATE_PAUSED
            val pbState = PlaybackState.Builder()
                .setActions(actions)
                .setState(state, positionMs.coerceAtLeast(0L), if (isPlaying) 1.0f else 0.0f)
                .build()
            session.setPlaybackState(pbState)
            session.isActive = true
        } catch (_: Exception) {
        }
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
                    "hasNotificationPermission" -> result.success(hasNotificationPermission())
                    "requestNotificationPermission" -> requestNotificationPermission(result)
                    "requestStartupPermissions" -> requestStartupPermissions(result)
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
                    "openNotificationSettings" -> {
                        try {
                            val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                                    putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                            } else {
                                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                    data = Uri.fromParts("package", packageName, null)
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "openBatterySettings" -> {
                        try {
                            val intent = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (_: Exception) {
                            try {
                                val fallback = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                    data = Uri.fromParts("package", packageName, null)
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(fallback)
                                result.success(true)
                            } catch (_: Exception) {
                                result.success(false)
                            }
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
                                lastPositionMs = it.currentPosition.toLong()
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
                            lastPlaying = false
                            updateMediaSessionPlaybackState(false, lastPositionMs)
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
                                lastPlaying = true
                                updateMediaSessionPlaybackState(true, it.currentPosition.toLong())
                                startProgressTicker()
                            }
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "seekTo" -> {
                        val posMs = (call.argument<Int>("positionMs") ?: 0).coerceAtLeast(0)
                        lastPositionMs = posMs.toLong()
                        try {
                            mediaPlayer?.seekTo(posMs)
                        } catch (_: Exception) {
                        }
                        updateMediaSessionPlaybackState(lastPlaying, lastPositionMs)
                        result.success(true)
                    }
                    "stop" -> {
                        releasePlayer()
                        updateMediaSessionPlaybackState(false, 0L)
                        SonaPlaybackService.stopService(this)
                        result.success(true)
                    }
                    "setVolume" -> {
                        val v = (call.argument<Double>("volume") ?: 1.0).toFloat().coerceIn(0f, 1f)
                        volumeLevel = v
                        mediaPlayer?.setVolume(v, v)
                        result.success(true)
                    }
                    "updateNowPlaying" -> {
                        val newTitle = call.argument<String>("title") ?: "Sona"
                        val newArtist = call.argument<String>("artist") ?: "سُنا"
                        val newAlbum = call.argument<String>("album") ?: "Sona"
                        val newDur = (call.argument<Int>("durationMs") ?: 0).toLong().coerceAtLeast(0L)
                        val newPos = (call.argument<Int>("positionMs") ?: 0).toLong().coerceAtLeast(0L)
                        val newColor = call.argument<Int>("accentColor") ?: lastAccentColor
                        val newPlaying = call.argument<Boolean>("isPlaying") ?: false
                        val newCoverPath = call.argument<String>("coverFilePath")
                        val newCoverAsset = call.argument<String>("coverAsset")
                        notificationEnabled = call.argument<Boolean>("showNotification") ?: true

                        val coverChanged = newCoverPath != lastCoverPath || newCoverAsset != lastCoverAsset
                        val metaChanged = coverChanged || newTitle != lastTitle || newArtist != lastArtist || newDur != lastDurationMs

                        lastTitle = newTitle
                        lastArtist = newArtist
                        lastAlbum = newAlbum
                        if (newDur > 0) lastDurationMs = newDur
                        lastPositionMs = newPos
                        lastAccentColor = newColor
                        lastPlaying = newPlaying
                        lastCoverPath = newCoverPath
                        lastCoverAsset = newCoverAsset

                        ioExecutor.execute {
                            val bmp = if (coverChanged || lastCoverBitmap == null) {
                                loadCoverBitmap(lastCoverPath, lastCoverAsset)?.let { raw ->
                                    SonaPlaybackService.buildStyledArtwork(raw, lastAccentColor).also {
                                        lastCoverBitmap = it
                                    }
                                }
                            } else {
                                lastCoverBitmap
                            }
                            if (!isAlive) return@execute
                            mainHandler.post {
                                if (!isAlive) return@post
                                if (metaChanged) {
                                    updateMediaSessionMetadata(
                                        lastTitle,
                                        lastArtist,
                                        lastAlbum,
                                        lastDurationMs,
                                        bmp
                                    )
                                }
                                SonaWidgetProvider.updateAll(
                                    this,
                                    lastTitle,
                                    lastArtist,
                                    lastPlaying,
                                    bmp
                                )
                                updateMediaSessionPlaybackState(lastPlaying, lastPositionMs)
                                if (notificationEnabled) {
                                    SonaPlaybackService.updateNotification(
                                        this,
                                        mediaSession?.sessionToken,
                                        lastTitle,
                                        lastArtist,
                                        lastAlbum,
                                        lastAccentColor,
                                        lastPlaying,
                                        bmp
                                    )
                                } else {
                                    SonaPlaybackService.stopService(this)
                                }
                            }
                        }
                        result.success(true)
                    }
                    "fetchOnlineLyrics" -> {
                        val title = call.argument<String>("title") ?: ""
                        val artist = call.argument<String>("artist") ?: ""
                        val durationSec = ((call.argument<Int>("durationMs") ?: 0) / 1000)
                        ioExecutor.execute {
                            val response = fetchLyricsSmart(title, artist, durationSec)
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
                "Sona Media Player",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Modern lockscreen and shade media controls for Sona"
                setShowBadge(false)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            }
            notificationManager?.createNotificationChannel(channel)
        }
    }

    private fun loadCoverBitmap(filePath: String?, assetPath: String?): Bitmap? {
        try {
            val decoded = when {
                !filePath.isNullOrBlank() && File(filePath).exists() ->
                    BitmapFactory.decodeFile(filePath)
                !assetPath.isNullOrBlank() ->
                    assets.open("flutter_assets/$assetPath").use { BitmapFactory.decodeStream(it) }
                else -> null
            }
            if (decoded != null) {
                // High crisp resolution (512px max) for Android 16/17 & Xiaomi HyperOS blur cards
                val maxSide = 512
                val w = decoded.width
                val h = decoded.height
                if (w > maxSide || h > maxSide) {
                    val scale = maxSide.toFloat() / maxOf(w, h)
                    return Bitmap.createScaledBitmap(
                        decoded,
                        (w * scale).toInt().coerceAtLeast(1),
                        (h * scale).toInt().coerceAtLeast(1),
                        true
                    )
                }
                return decoded
            }
        } catch (_: Exception) {
        }
        return BitmapFactory.decodeResource(resources, R.mipmap.ic_launcher)
    }

    /**
     * Modern MediaSession-backed Notification styled automatically by Android 13-17, Pixel,
     * Samsung One UI, and Xiaomi HyperOS with blurred album art, wavy seekbar, lockscreen controls,
     * and headset/Bluetooth actions!
     */
    private fun postModernMediaNotification(
        title: String,
        artist: String,
        isPlaying: Boolean,
        accentColor: Int,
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
                "Previous",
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
                .setShowWhen(false)
                .setColor(accentColor)
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .setCategory(Notification.CATEGORY_TRANSPORT)
                .addAction(prevAction)
                .addAction(toggleAction)
                .addAction(nextAction)

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                builder.setColorized(true)
            }
            if (coverBmp != null) {
                builder.setLargeIcon(coverBmp)
            }

            val style = Notification.MediaStyle()
                .setShowActionsInCompactView(0, 1, 2)
            mediaSession?.sessionToken?.let { token ->
                style.setMediaSession(token)
            }
            builder.setStyle(style)

            notificationManager?.notify(NOTIF_ID, builder.build())
        } catch (_: Exception) {
        }
    }

    /**
     * Multi-stage LRCLIB synced lyrics fetcher:
     * 1) Cleans noisy tags/brackets from track & artist names.
     * 2) Tries exact /api/get first.
     * 3) Automatically falls back to fuzzy /api/search picking best synced match!
     * 4) Parses real [mm:ss.xx] timestamps into structured items for millisecond-accurate sync & tap-to-seek!
     */
    private fun fetchLyricsSmart(rawTitle: String, rawArtist: String, durationSec: Int): Map<String, Any?> {
        val cleanTitle = cleanSearchQuery(rawTitle)
        val cleanArtist = cleanSearchQuery(rawArtist).let {
            if (it.equals("unknown artist", true) || it.equals("unknown", true)) "" else it
        }

        // Stage 1: Exact /api/get
        try {
            if (cleanTitle.isNotBlank()) {
                val encTrack = URLEncoder.encode(cleanTitle, "UTF-8")
                val encArtist = URLEncoder.encode(cleanArtist, "UTF-8")
                val durParam = if (durationSec > 10) "&duration=$durationSec" else ""
                val obj = httpGetJson("https://lrclib.net/api/get?track_name=$encTrack&artist_name=$encArtist$durParam")
                if (obj != null) {
                    val parsed = parseLrclibObject(obj)
                    if (parsed != null) return parsed
                }
            }
        } catch (_: Exception) {
        }

        // Stage 2: Fuzzy /api/search fallback (handles Persian titles, remixes, slight spelling mismatches!)
        try {
            val q = "$cleanArtist $cleanTitle".trim().ifBlank { rawTitle.trim() }
            val encQ = URLEncoder.encode(q, "UTF-8")
            val body = httpGetString("https://lrclib.net/api/search?q=$encQ")
            if (body != null && body.trimStart().startsWith("[")) {
                val arr = JSONArray(body)
                var bestSynced: JSONObject? = null
                var bestPlain: JSONObject? = null
                for (i in 0 until arr.length().coerceAtMost(8)) {
                    val item = arr.optJSONObject(i) ?: continue
                    val hasSynced = item.optString("syncedLyrics", "").isNotBlank()
                    val hasPlain = item.optString("plainLyrics", "").isNotBlank()
                    if (hasSynced && bestSynced == null) bestSynced = item
                    if (hasPlain && bestPlain == null) bestPlain = item
                }
                val chosen = bestSynced ?: bestPlain
                if (chosen != null) {
                    val parsed = parseLrclibObject(chosen)
                    if (parsed != null) return parsed
                }
            }
        } catch (_: Exception) {
        }

        return mapOf(
            "ok" to false,
            "synced" to false,
            "items" to emptyList<Map<String, Any?>>(),
            "lines" to emptyList<String>(),
            "source" to "not_found"
        )
    }

    private fun parseLrclibObject(obj: JSONObject): Map<String, Any?>? {
        val synced = obj.optString("syncedLyrics", "").trim()
        val plain = obj.optString("plainLyrics", "").trim()
        val timestampRegex = Regex("^\\[(\\d{1,2}):(\\d{2})(?:\\.(\\d{1,3}))?]\\s*(.*)$")

        if (synced.isNotBlank()) {
            val items = mutableListOf<Map<String, Any?>>()
            val plainLines = mutableListOf<String>()
            for (rawLine in synced.lines()) {
                val match = timestampRegex.matchEntire(rawLine.trim())
                if (match != null) {
                    val min = match.groupValues[1].toIntOrNull() ?: 0
                    val sec = match.groupValues[2].toIntOrNull() ?: 0
                    val fracStr = match.groupValues[3]
                    val msPart = when (fracStr.length) {
                        1 -> (fracStr.toIntOrNull() ?: 0) * 100
                        2 -> (fracStr.toIntOrNull() ?: 0) * 10
                        3 -> fracStr.toIntOrNull() ?: 0
                        else -> 0
                    }
                    val text = match.groupValues[4].trim()
                    if (text.isNotBlank()) {
                        items.add(mapOf("timeMs" to (min * 60_000 + sec * 1_000 + msPart), "text" to text))
                        plainLines.add(text)
                    }
                }
            }
            if (items.isNotEmpty()) {
                return mapOf(
                    "ok" to true,
                    "synced" to true,
                    "items" to items,
                    "lines" to plainLines,
                    "source" to "LRCLIB"
                )
            }
        }

        if (plain.isNotBlank()) {
            val lines = plain.lines().map { it.trim() }.filter { it.isNotBlank() }.take(120)
            if (lines.isNotEmpty()) {
                val items = lines.map { mapOf("timeMs" to null, "text" to it) }
                return mapOf(
                    "ok" to true,
                    "synced" to false,
                    "items" to items,
                    "lines" to lines,
                    "source" to "LRCLIB"
                )
            }
        }
        return null
    }

    private fun cleanSearchQuery(input: String): String {
        return input
            .replace(Regex("\\s*\\((official|audio|video|lyrics|lyric|320|128|hq|hd|music|feat.*?|ft\\..*?)\\)", RegexOption.IGNORE_CASE), "")
            .replace(Regex("\\s*\\[(official|audio|video|lyrics|320|128|hq|hd).*?]", RegexOption.IGNORE_CASE), "")
            .replace(Regex("(?i)\\b(320|128|mp3|flac|copy|remix|final)\\b"), "")
            .replace('_', ' ')
            .replace(Regex("\\s+"), " ")
            .trim()
    }

    private fun httpGetJson(urlStr: String): JSONObject? {
        val s = httpGetString(urlStr) ?: return null
        return try {
            JSONObject(s)
        } catch (_: Exception) {
            null
        }
    }

    private fun httpGetString(urlStr: String): String? {
        val conn = (URL(urlStr).openConnection() as HttpURLConnection).apply {
            connectTimeout = 8000
            readTimeout = 8000
            requestMethod = "GET"
            setRequestProperty("User-Agent", "SonaMusicPlayer/2.0.0 (Android)")
            setRequestProperty("Accept", "application/json")
        }
        return try {
            val code = conn.responseCode
            if (code in 200..299) {
                BufferedReader(InputStreamReader(conn.inputStream)).use { it.readText() }
            } else null
        } finally {
            conn.disconnect()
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

    private fun hasNotificationPermission(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            return ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) ==
                PackageManager.PERMISSION_GRANTED
        }
        return true
    }

    private fun requestAudioPermission(result: MethodChannel.Result) {
        if (hasAudioPermission()) {
            result.success(true)
            return
        }
        pendingPermResult = result
        ActivityCompat.requestPermissions(this, arrayOf(requiredAudioPermission()), REQ_AUDIO_PERMISSION)
    }

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (hasNotificationPermission() || Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(true)
            return
        }
        pendingNotifResult = result
        ActivityCompat.requestPermissions(
            this,
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            REQ_NOTIF_PERMISSION
        )
    }

    private fun requestStartupPermissions(result: MethodChannel.Result) {
        val needed = mutableListOf<String>()
        if (!hasAudioPermission()) {
            needed.add(requiredAudioPermission())
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU && !hasNotificationPermission()) {
            needed.add(Manifest.permission.POST_NOTIFICATIONS)
        }
        if (needed.isEmpty()) {
            result.success(mapOf("audio" to true, "notification" to true))
            return
        }
        pendingStartupResult = result
        ActivityCompat.requestPermissions(this, needed.toTypedArray(), REQ_STARTUP_PERMISSIONS)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        when (requestCode) {
            REQ_AUDIO_PERMISSION -> {
                val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
                pendingPermResult?.success(granted)
                pendingPermResult = null
            }
            REQ_NOTIF_PERMISSION -> {
                val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
                pendingNotifResult?.success(granted)
                pendingNotifResult = null
            }
            REQ_STARTUP_PERMISSIONS -> {
                pendingStartupResult?.success(
                    mapOf(
                        "audio" to hasAudioPermission(),
                        "notification" to hasNotificationPermission()
                    )
                )
                pendingStartupResult = null
            }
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
        val durationMs: Long,
        val sizeBytes: Long,
        val dateAddedSec: Long,
        val mimeType: String
    )

    private fun performSmartDeviceScan(strictDupe: Boolean): Map<String, Any?> {
        val candidates = LinkedHashMap<String, CandidateAudio>()
        val seenPaths = HashSet<String>()
        var mediaStoreCount = 0
        var filesQueryCount = 0
        var directScanCount = 0
        var volumeCount = 1
        var errorMessage: String? = null

        val coversDir = File(filesDir, "covers").apply { mkdirs() }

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

        val audioProjection = arrayOf(
            MediaStore.Audio.Media._ID,
            MediaStore.Audio.Media.TITLE,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.ALBUM,
            MediaStore.Audio.Media.DURATION,
            MediaStore.Audio.Media.DISPLAY_NAME,
            MediaStore.Audio.Media.SIZE,
            MediaStore.Audio.Media.DATE_ADDED,
            MediaStore.Audio.Media.MIME_TYPE,
            MediaStore.Audio.Media.IS_RINGTONE,
            MediaStore.Audio.Media.IS_ALARM,
            MediaStore.Audio.Media.IS_NOTIFICATION,
            MediaStore.Audio.Media.DATA
        )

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
                        if (durMs in 1..4999) continue

                        val mediaId = cursor.getLong(idCol)
                        val contentUri = ContentUris.withAppendedId(uri, mediaId).toString()
                        val displayName = (if (nameCol >= 0) cursor.getString(nameCol) else null)?.trim()
                            ?: dataPath?.substringAfterLast('/')
                            ?: "Track_$mediaId.mp3"
                        val sizeBytes = if (sizeCol >= 0 && !cursor.isNull(sizeCol)) cursor.getLong(sizeCol).coerceAtLeast(0L) else 0L
                        val mimeType = (if (mimeCol >= 0) cursor.getString(mimeCol) else null)?.trim().orEmpty()

                        if (sizeBytes in 1..16000) continue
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
                            durationMs = durMs,
                            sizeBytes = sizeBytes,
                            dateAddedSec = if (addedCol >= 0 && !cursor.isNull(addedCol)) cursor.getLong(addedCol) else (System.currentTimeMillis() / 1000L),
                            mimeType = mimeType
                        )
                        mediaStoreCount++
                    }
                }
            } catch (e: Exception) {
                errorMessage = e.message
            }
        }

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
                            durationMs = 0L,
                            sizeBytes = sizeBytes,
                            dateAddedSec = if (addedCol >= 0 && !cursor.isNull(addedCol)) cursor.getLong(addedCol) else (System.currentTimeMillis() / 1000L),
                            mimeType = mimeType
                        )
                        filesQueryCount++
                    }
                }
            } catch (_: Exception) {
            }
        }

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
                        durationMs = 0L,
                        sizeBytes = file.length(),
                        dateAddedSec = file.lastModified() / 1000L,
                        mimeType = ""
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

        val tracks = mutableListOf<Map<String, Any?>>()
        val blockedDuplicates = mutableListOf<Map<String, Any?>>()
        val seenHashes = mutableMapOf<String, String>()
        val seenSignatures = mutableMapOf<String, String>()
        val enrichmentQueue = mutableListOf<Triple<String, String, String?>>()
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

            val cachedArtFile = File(coversDir, "${c.idKey}.jpg")
            val coverPath: String? = if (cachedArtFile.exists() && cachedArtFile.length() > 500) {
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

            if (artFile.exists() && artFile.length() > 500) {
                val palette = extractDominantPalette(artFile)
                if (palette != null) {
                    updates["primaryColor"] = palette.first
                    updates["secondaryColor"] = palette.second
                    changed = true
                }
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

    private fun extractDominantPalette(file: File): Pair<Int, Int>? {
        return try {
            val raw = BitmapFactory.decodeFile(file.absolutePath) ?: return null
            val small = Bitmap.createScaledBitmap(raw, 16, 16, true)
            if (small !== raw) raw.recycle()
            val hsv = FloatArray(3)
            var bestColor = Color.rgb(118, 66, 168)
            var bestScore = -1.0f
            var avgR = 0L
            var avgG = 0L
            var avgB = 0L
            var count = 0

            for (y in 0 until small.height) {
                for (x in 0 until small.width) {
                    val px = small.getPixel(x, y)
                    val r = Color.red(px)
                    val g = Color.green(px)
                    val b = Color.blue(px)
                    avgR += r; avgG += g; avgB += b; count++
                    Color.colorToHSV(px, hsv)
                    // Favor rich, saturated, mid-luminance hues suitable for dark glass aurora!
                    val lumWeight = 1.0f - kotlin.math.abs(hsv[2] - 0.58f) * 1.4f
                    val score = (hsv[1] * 1.6f) * lumWeight.coerceAtLeast(0.15f)
                    if (score > bestScore && hsv[2] > 0.14f && hsv[2] < 0.94f) {
                        bestScore = score
                        bestColor = px
                    }
                }
            }
            small.recycle()
            val pHsv = FloatArray(3)
            Color.colorToHSV(bestColor, pHsv)
            if (pHsv[1] < 0.18f && count > 0) {
                val avg = Color.rgb((avgR / count).toInt(), (avgG / count).toInt(), (avgB / count).toInt())
                Color.colorToHSV(avg, pHsv)
            }
            // Clamp saturation & value for crisp white text contrast on dark glass
            pHsv[1] = pHsv[1].coerceIn(0.42f, 0.78f)
            pHsv[2] = pHsv[2].coerceIn(0.48f, 0.72f)
            val primary = Color.HSVToColor(pHsv)

            val sHsv = floatArrayOf(
                (pHsv[0] + 28f) % 360f,
                (pHsv[1] * 0.92f).coerceIn(0.35f, 0.72f),
                (pHsv[2] * 0.48f).coerceIn(0.18f, 0.34f)
            )
            val secondary = Color.HSVToColor(sHsv)
            Pair(primary, secondary)
        } catch (_: Exception) {
            null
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
                    lastPlaying = true
                    updateMediaSessionPlaybackState(true, it.currentPosition.toLong())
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

            mp.setOnPreparedListener { readyMp ->
                if (!isAlive || mediaPlayer !== readyMp) return@setOnPreparedListener
                try {
                    if (startPosMs > 0) readyMp.seekTo(startPosMs)
                    readyMp.start()
                    lastPlaying = true
                    lastDurationMs = readyMp.duration.coerceAtLeast(0).toLong()
                    lastPositionMs = readyMp.currentPosition.toLong()
                    updateMediaSessionMetadata(lastTitle, lastArtist, lastAlbum, lastDurationMs, lastCoverBitmap)
                    updateMediaSessionPlaybackState(true, lastPositionMs)
                    if (notificationEnabled) {
                        SonaPlaybackService.updateNotification(
                            this,
                            mediaSession?.sessionToken,
                            lastTitle,
                            lastArtist,
                            lastAlbum,
                            lastAccentColor,
                            true,
                            lastCoverBitmap
                        )
                    }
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
                } catch (_: Throwable) {
                }
            }
            mediaPlayer = mp
            currentSourceKey = key
            mp.prepareAsync()
            result.success(true)
        } catch (_: Exception) {
            result.success(false)
        }
    }

    private fun startProgressTicker() {
        mainHandler.removeCallbacks(progressRunnable)
        if (isAlive) {
            mainHandler.post(progressRunnable)
        }
    }

    private fun requestAudioFocus() {
        val am = audioManager ?: return
        try {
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
        } catch (_: Throwable) {
        }
    }

    private fun releasePlayer() {
        mainHandler.removeCallbacks(progressRunnable)
        try {
            mediaPlayer?.stop()
        } catch (_: Throwable) {
        }
        try {
            mediaPlayer?.release()
        } catch (_: Throwable) {
        }
        mediaPlayer = null
        currentSourceKey = null
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                focusRequest?.let { audioManager?.abandonAudioFocusRequest(it) }
            }
        } catch (_: Throwable) {
        }
    }

    private fun emitEvent(payload: Map<String, Any?>) {
        if (!isAlive) return
        mainHandler.post {
            if (!isAlive) return@post
            try {
                eventSink?.success(payload)
            } catch (_: Throwable) {
            }
        }
    }

    override fun onDestroy() {
        isAlive = false
        eventSink = null
        if (instanceRef?.get() === this) {
            instanceRef?.clear()
            instanceRef = null
        }
        mediaChangeDebouncer?.let { mainHandler.removeCallbacks(it) }
        mediaChangeDebouncer = null
        mainHandler.removeCallbacksAndMessages(null)

        // Detach MediaPlayer immediately and release off the UI thread so exit transition stays 60/120 FPS
        val mpToRelease = mediaPlayer
        mediaPlayer = null
        currentSourceKey = null
        val focusToAbandon = focusRequest
        focusRequest = null
        val am = audioManager
        if (mpToRelease != null || focusToAbandon != null) {
            Thread {
                try {
                    mpToRelease?.stop()
                } catch (_: Throwable) {
                }
                try {
                    mpToRelease?.release()
                } catch (_: Throwable) {
                }
                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && focusToAbandon != null) {
                        am?.abandonAudioFocusRequest(focusToAbandon)
                    }
                } catch (_: Throwable) {
                }
            }.apply {
                isDaemon = true
                start()
            }
        }

        SonaPlaybackService.stopService(this)
        try {
            mediaSession?.isActive = false
            mediaSession?.release()
        } catch (_: Throwable) {
        }
        mediaSession = null
        mediaObserver?.let {
            try {
                contentResolver.unregisterContentObserver(it)
            } catch (_: Throwable) {
            }
        }
        mediaObserver = null
        try {
            ioExecutor.shutdownNow()
        } catch (_: Throwable) {
        }
        try {
            coverExecutor.shutdownNow()
        } catch (_: Throwable) {
        }
        super.onDestroy()
    }
}
