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

            builder
                .setSmallIcon(R.drawable.ic_sona_stat)
                .setContentTitle(lastTitle)
                .setContentText(lastArtist)
                .setSubText(lastAlbum.ifBlank { "Sona" })
                .setContentIntent(contentPending)
                .setOngoing(lastPlaying)
                .setOnlyAlertOnce(true)
                .setShowWhen(false)
                .setColor(lastAccentColor)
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
