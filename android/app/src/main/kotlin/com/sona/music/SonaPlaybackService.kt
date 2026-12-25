package com.sona.music

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.graphics.Bitmap
import android.graphics.Color
import android.media.session.MediaSession
import android.os.Build
import android.os.Bundle
import android.os.IBinder
import androidx.core.content.ContextCompat

/**
 * Zero-crash Foreground MediaPlayback Service engineered for Android 13-17 & Xiaomi HyperOS 3+.
 * Guards startForeground against permission, background-start, and detached-session crashes.
 */
class SonaPlaybackService : Service() {
    companion object {
        const val CHANNEL_ID = "sona_media_hyperos_v3"
        const val NOTIF_ID = 7072

        const val ACTION_UPDATE = "com.sona.music.SERVICE_UPDATE"
        const val ACTION_STOP = "com.sona.music.SERVICE_STOP"

        @Volatile
        var sharedSessionToken: MediaSession.Token? = null

        @Volatile
        var sharedCoverBitmap: Bitmap? = null

        @Volatile
        var lastTitle: String = "Sona"

        @Volatile
        var lastArtist: String = "سُنا"

        @Volatile
        var lastAlbum: String = "Sona Audio"

        @Volatile
        var lastAccentColor: Int = Color.parseColor("#6FA8DC")

        @Volatile
        var lastPlaying: Boolean = false

        @Volatile
        var isServiceRunning: Boolean = false

        fun hasNotifPermission(context: Context): Boolean {
            return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) ==
                    PackageManager.PERMISSION_GRANTED
            } else {
                true
            }
        }

        fun updateNotification(
            context: Context,
            token: MediaSession.Token?,
            title: String,
            artist: String,
            album: String,
            accentColor: Int,
            isPlaying: Boolean,
            coverBmp: Bitmap?
        ) {
            sharedSessionToken = token
            sharedCoverBitmap = coverBmp
            lastTitle = title
            lastArtist = artist
            lastAlbum = album
            lastAccentColor = accentColor
            lastPlaying = isPlaying

            if (!hasNotifPermission(context)) return

            val appCtx = context.applicationContext
            // Never trigger startForegroundService while paused or without active playback session
            if (!isPlaying) {
                postDirectNotification(appCtx)
                return
            }

            val intent = Intent(appCtx, SonaPlaybackService::class.java).apply {
                action = ACTION_UPDATE
            }
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    ContextCompat.startForegroundService(appCtx, intent)
                } else {
                    appCtx.startService(intent)
                }
            } catch (_: Throwable) {
                postDirectNotification(appCtx)
            }
        }

        fun stopService(context: Context) {
            val appCtx = context.applicationContext
            lastPlaying = false
            sharedSessionToken = null
            try {
                val nm = appCtx.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                nm?.cancel(NOTIF_ID)
            } catch (_: Throwable) {
            }
            try {
                appCtx.stopService(Intent(appCtx, SonaPlaybackService::class.java))
            } catch (_: Throwable) {
            }
        }

        fun ensureChannel(context: Context) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                try {
                    val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                        ?: return
                    val channel = NotificationChannel(
                        CHANNEL_ID,
                        "Sona Media Controls",
                        NotificationManager.IMPORTANCE_LOW
                    ).apply {
                        description = "Lockscreen, shade & Xiaomi HyperOS 3+ media controls for Sona"
                        setShowBadge(false)
                        enableVibration(false)
                        setSound(null, null)
                        lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                    }
                    nm.createNotificationChannel(channel)
                } catch (_: Throwable) {
                }
            }
        }

        fun tuneAmbientBackgroundColor(rawColor: Int): Int {
            val hsv = FloatArray(3)
            Color.colorToHSV(rawColor, hsv)
            // Keep rich velvety mood with guaranteed high contrast for white text & media controls
            hsv[1] = hsv[1].coerceIn(0.38f, 0.62f)
            hsv[2] = hsv[2].coerceIn(0.22f, 0.36f)
            return Color.HSVToColor(hsv)
        }

        fun buildStyledArtwork(src: Bitmap, accentColor: Int): Bitmap {
            val size = 512
            val out = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
            val canvas = android.graphics.Canvas(out)

            // Soft deep ambient canvas behind cover art
            val bgPaint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG)
            val deepA = tuneAmbientBackgroundColor(accentColor)
            val deepB = Color.rgb(
                (Color.red(deepA) * 0.42f).toInt(),
                (Color.green(deepA) * 0.42f).toInt(),
                (Color.blue(deepA) * 0.50f).toInt()
            )
            bgPaint.shader = android.graphics.LinearGradient(
                0f, 0f, size.toFloat(), size.toFloat(),
                deepA, deepB,
                android.graphics.Shader.TileMode.CLAMP
            )
            val outerRect = android.graphics.RectF(0f, 0f, size.toFloat(), size.toFloat())
            canvas.drawRoundRect(outerRect, 64f, 64f, bgPaint)

            // Draw centered rounded album art with smooth aspect fill
            val inset = 22f
            val artRect = android.graphics.RectF(inset, inset, size - inset, size - inset)
            val clipPath = android.graphics.Path().apply {
                addRoundRect(artRect, 48f, 48f, android.graphics.Path.Direction.CW)
            }
            canvas.save()
            canvas.clipPath(clipPath)
            val scale = maxOf(artRect.width() / src.width, artRect.height() / src.height)
            val drawW = src.width * scale
            val drawH = src.height * scale
            val left = artRect.centerX() - drawW / 2f
            val top = artRect.centerY() - drawH / 2f
            val srcPaint = android.graphics.Paint(
                android.graphics.Paint.ANTI_ALIAS_FLAG or android.graphics.Paint.FILTER_BITMAP_FLAG
            )
            canvas.drawBitmap(src, null, android.graphics.RectF(left, top, left + drawW, top + drawH), srcPaint)

            // Subtle bottom atmospheric gradient vignette for cohesive shade blending
            val vigPaint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG)
            vigPaint.shader = android.graphics.LinearGradient(
                0f, artRect.top, 0f, artRect.bottom,
                intArrayOf(Color.argb(38, 255, 255, 255), Color.TRANSPARENT, Color.argb(85, 4, 6, 14)),
                floatArrayOf(0f, 0.35f, 1f),
                android.graphics.Shader.TileMode.CLAMP
            )
            canvas.drawRect(artRect, vigPaint)
            canvas.restore()

            // Crisp soft luminous rim around artwork
            val rimPaint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply {
                style = android.graphics.Paint.Style.STROKE
                strokeWidth = 3f
                shader = android.graphics.LinearGradient(
                    0f, 0f, 0f, size.toFloat(),
                    Color.argb(120, 255, 255, 255),
                    Color.argb(30, 255, 255, 255),
                    android.graphics.Shader.TileMode.CLAMP
                )
            }
            canvas.drawRoundRect(artRect, 48f, 48f, rimPaint)
            return out
        }

        fun buildMediaNotification(context: Context): Notification {
            ensureChannel(context)

            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val contentPending = PendingIntent.getActivity(
                context,
                300,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val prevAction = Notification.Action.Builder(
                R.drawable.ic_sona_prev,
                "Previous",
                SonaWidgetProvider.actionPendingIntent(context, SonaWidgetProvider.ACTION_PREV, 301)
            ).build()
            val toggleAction = Notification.Action.Builder(
                if (lastPlaying) R.drawable.ic_sona_pause else R.drawable.ic_sona_play,
                if (lastPlaying) "Pause" else "Play",
                SonaWidgetProvider.actionPendingIntent(context, SonaWidgetProvider.ACTION_TOGGLE, 302)
            ).build()
            val nextAction = Notification.Action.Builder(
                R.drawable.ic_sona_next,
                "Next",
                SonaWidgetProvider.actionPendingIntent(context, SonaWidgetProvider.ACTION_NEXT, 303)
            ).build()

            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(context, CHANNEL_ID)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context)
            }

            val extras = Bundle().apply {
                putBoolean("android.media.playback.ALWAYS_RESERVE_SPACE_FOR.ACTION_SKIP_TO_PREVIOUS", true)
                putBoolean("android.media.playback.ALWAYS_RESERVE_SPACE_FOR.ACTION_SKIP_TO_NEXT", true)
                if (Build.VERSION.SDK_INT >= 36) {
                    putBoolean("android.requestPromotedOngoing", true)
                }
            }

            val tunedBg = tuneAmbientBackgroundColor(lastAccentColor)

            builder
                .setSmallIcon(R.drawable.ic_sona_stat)
                .setContentTitle(lastTitle)
                .setContentText(lastArtist)
                .setSubText(lastAlbum.ifBlank { "Sona" })
                .setContentIntent(contentPending)
                .setOngoing(lastPlaying)
                .setOnlyAlertOnce(true)
                .setShowWhen(false)
                .setColor(tunedBg)
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .setCategory(Notification.CATEGORY_TRANSPORT)
                .setPriority(Notification.PRIORITY_LOW)
                .addExtras(extras)
                .addAction(prevAction)
                .addAction(toggleAction)
                .addAction(nextAction)

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                builder.setColorized(true)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
            }
            sharedCoverBitmap?.takeIf { !it.isRecycled }?.let { bmp ->
                builder.setLargeIcon(bmp)
            }

            val style = Notification.MediaStyle()
                .setShowActionsInCompactView(0, 1, 2)
            sharedSessionToken?.let { token ->
                style.setMediaSession(token)
            }
            builder.setStyle(style)

            return builder.build()
        }

        private fun postDirectNotification(context: Context) {
            if (!hasNotifPermission(context)) return
            try {
                val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                nm?.notify(NOTIF_ID, buildMediaNotification(context))
            } catch (_: Throwable) {
            }
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        isServiceRunning = true
        ensureChannel(this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopForegroundCompat(true)
            stopSelf()
            return START_NOT_STICKY
        }

        if (!hasNotifPermission(this)) {
            stopSelf()
            return START_NOT_STICKY
        }

        try {
            val notif = buildMediaNotification(this)
            if (lastPlaying) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    startForeground(
                        NOTIF_ID,
                        notif,
                        ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
                    )
                } else {
                    startForeground(NOTIF_ID, notif)
                }
            } else {
                stopForegroundCompat(false)
                val nm = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                nm?.notify(NOTIF_ID, notif)
            }
        } catch (_: Throwable) {
            try {
                stopForegroundCompat(false)
                postDirectNotification(this)
            } catch (_: Throwable) {
            }
        }
        return START_NOT_STICKY
    }

    private fun stopForegroundCompat(removeNotification: Boolean) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                stopForeground(if (removeNotification) STOP_FOREGROUND_REMOVE else STOP_FOREGROUND_DETACH)
            } else {
                @Suppress("DEPRECATION")
                stopForeground(removeNotification)
            }
        } catch (_: Throwable) {
        }
    }

    override fun onDestroy() {
        isServiceRunning = false
        super.onDestroy()
    }
}
