package com.sona.music

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.widget.RemoteViews

class SonaWidgetProvider : AppWidgetProvider() {
    companion object {
        const val ACTION_PREV = "com.sona.music.ACTION_PREV"
        const val ACTION_TOGGLE = "com.sona.music.ACTION_TOGGLE"
        const val ACTION_NEXT = "com.sona.music.ACTION_NEXT"

        fun updateAll(
            context: Context,
            title: String,
            artist: String,
            isPlaying: Boolean,
            coverBitmap: Bitmap? = null
        ) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, SonaWidgetProvider::class.java))
            if (ids.isEmpty()) return

            val prefs = context.getSharedPreferences("sona_widget_prefs", Context.MODE_PRIVATE)
            prefs.edit()
                .putString("title", title)
                .putString("artist", artist)
                .putBoolean("playing", isPlaying)
                .apply()

            for (id in ids) {
                val views = buildViews(context, title, artist, isPlaying, coverBitmap)
                manager.updateAppWidget(id, views)
            }
        }

        private fun buildViews(
            context: Context,
            title: String,
            artist: String,
            isPlaying: Boolean,
            coverBitmap: Bitmap?
        ): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.sona_widget)
            views.setTextViewText(R.id.sona_widget_title, title)
            views.setTextViewText(R.id.sona_widget_artist, artist)
            views.setImageViewResource(
                R.id.sona_widget_toggle,
                if (isPlaying) R.drawable.ic_sona_pause else R.drawable.ic_sona_play
            )
            if (coverBitmap != null) {
                views.setImageViewBitmap(R.id.sona_widget_art, coverBitmap)
            } else {
                views.setImageViewResource(R.id.sona_widget_art, R.mipmap.ic_launcher)
            }

            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
            views.setOnClickPendingIntent(
                R.id.sona_widget_root,
                PendingIntent.getActivity(
                    context,
                    0,
                    openIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            )
            views.setOnClickPendingIntent(
                R.id.sona_widget_prev,
                actionPendingIntent(context, ACTION_PREV, 101)
            )
            views.setOnClickPendingIntent(
                R.id.sona_widget_toggle,
                actionPendingIntent(context, ACTION_TOGGLE, 102)
            )
            views.setOnClickPendingIntent(
                R.id.sona_widget_next,
                actionPendingIntent(context, ACTION_NEXT, 103)
            )
            return views
        }

        fun actionPendingIntent(context: Context, action: String, reqCode: Int): PendingIntent {
            val intent = Intent(context, SonaMediaActionReceiver::class.java).apply {
                this.action = action
            }
            return PendingIntent.getBroadcast(
                context,
                reqCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val prefs = context.getSharedPreferences("sona_widget_prefs", Context.MODE_PRIVATE)
        val title = prefs.getString("title", "Sona") ?: "Sona"
        val artist = prefs.getString("artist", "سُنا · آماده پخش") ?: "سُنا · آماده پخش"
        val playing = prefs.getBoolean("playing", false)
        val art = BitmapFactory.decodeResource(context.resources, R.mipmap.ic_launcher)
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, buildViews(context, title, artist, playing, art))
        }
    }
}

class SonaMediaActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        val cmd = when (action) {
            SonaWidgetProvider.ACTION_PREV -> "prev"
            SonaWidgetProvider.ACTION_TOGGLE -> "toggle"
            SonaWidgetProvider.ACTION_NEXT -> "next"
            else -> return
        }
        MainActivity.dispatchRemoteControl(cmd)
    }
}
