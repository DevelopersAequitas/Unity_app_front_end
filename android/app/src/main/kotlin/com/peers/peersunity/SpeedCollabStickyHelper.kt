package com.peers.peersunity

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/**
 * Native Android manager for the Speed Collaboration LIVE sticky notification.
 *
 * Uses FLAG_ONGOING_EVENT | FLAG_NO_CLEAR + a deleteIntent BroadcastReceiver
 * (SpeedCollabStickyDismissReceiver) so that even on Android 14/15/16+ (where
 * the OS allows swiping away ongoing notifications), the notification
 * immediately re-pins silently until the event ends or cancel() is called.
 */
object SpeedCollabStickyHelper {
    private const val PREFS_NAME = "speed_collab_live_prefs"
    private const val KEY_ACTIVE = "active"
    private const val KEY_EVENT_ID = "event_id"
    private const val KEY_TITLE = "title"
    private const val KEY_END_TIME_MS = "end_time_ms"

    const val CHANNEL_ID = "peers_speed_collab_live_channel"
    private const val CHANNEL_NAME = "Speed Collaboration Live"
    private const val CHANNEL_DESC =
        "Persistent live notification while a Speed Collaboration event is active"
    const val NOTIFICATION_ID = 904201

    private const val ACTION_DISMISSED =
        "com.peers.peersunity.ACTION_SPEED_COLLAB_STICKY_DISMISSED"

    fun show(
        context: Context,
        eventId: String,
        title: String,
        endTimeMs: Long,
        silent: Boolean = false
    ) {
        val now = System.currentTimeMillis()
        if (endTimeMs > 0L && endTimeMs <= now) {
            cancel(context)
            return
        }

        val cleanTitle = title.trim().ifEmpty { "Speed Collaboration" }

        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_ACTIVE, true)
            .putString(KEY_EVENT_ID, eventId)
            .putString(KEY_TITLE, cleanTitle)
            .putLong(KEY_END_TIME_MS, endTimeMs)
            .apply()

        ensureChannel(context)

        val deepLinkUri = if (eventId.isNotBlank()) {
            Uri.parse("peersunity://speed-collaboration?event_id=$eventId")
        } else {
            Uri.parse("peersunity://speed-collaboration")
        }

        val tapIntent = Intent(Intent.ACTION_VIEW, deepLinkUri, context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or
                Intent.FLAG_ACTIVITY_CLEAR_TOP or
                Intent.FLAG_ACTIVITY_NEW_TASK
        }
        val tapPendingIntent = PendingIntent.getActivity(
            context,
            NOTIFICATION_ID,
            tapIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val deleteIntent = Intent(context, SpeedCollabStickyDismissReceiver::class.java).apply {
            action = ACTION_DISMISSED
        }
        val deletePendingIntent = PendingIntent.getBroadcast(
            context,
            NOTIFICATION_ID + 1,
            deleteIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val hasValidEnd = endTimeMs > now
        val remainingMs = if (hasValidEnd) {
            (endTimeMs - now).coerceIn(5_000L, 28_800_000L)
        } else {
            0L
        }

        val bodyText =
            "Speed Collaboration is live! Tap to join your 1-on-1 networking session."

        val builder = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("LIVE NOW · $cleanTitle")
            .setContentText(bodyText)
            .setSubText("LIVE NOW")
            .setColor(0xFF1D4ED8.toInt())
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_EVENT)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setOnlyAlertOnce(true)
            .setSilent(silent)
            .setContentIntent(tapPendingIntent)
            .setDeleteIntent(deletePendingIntent)
            .setStyle(
                NotificationCompat.BigTextStyle()
                    .bigText(bodyText)
                    .setBigContentTitle("LIVE NOW · $cleanTitle")
                    .setSummaryText("Peers Global · Speed Collaboration")
            )
            .addAction(0, "Join Live", tapPendingIntent)

        if (hasValidEnd) {
            builder
                .setShowWhen(true)
                .setWhen(endTimeMs)
                .setUsesChronometer(true)
                .setChronometerCountDown(true)
                .setTimeoutAfter(remainingMs)
        } else {
            builder.setShowWhen(false)
        }

        val notification = builder.build()
        notification.flags = notification.flags or
            Notification.FLAG_ONGOING_EVENT or
            Notification.FLAG_NO_CLEAR

        try {
            NotificationManagerCompat.from(context).notify(NOTIFICATION_ID, notification)
        } catch (_: SecurityException) {
            // POST_NOTIFICATIONS permission not granted on Android 13+
        }
    }

    fun repostIfStillLive(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val isActive = prefs.getBoolean(KEY_ACTIVE, false)
        if (!isActive) return

        val endTimeMs = prefs.getLong(KEY_END_TIME_MS, 0L)
        val now = System.currentTimeMillis()
        if (endTimeMs > 0L && now >= endTimeMs) {
            cancel(context)
            return
        }

        val eventId = prefs.getString(KEY_EVENT_ID, "") ?: ""
        val title = prefs.getString(KEY_TITLE, "Speed Collaboration") ?: "Speed Collaboration"

        show(
            context = context,
            eventId = eventId,
            title = title,
            endTimeMs = endTimeMs,
            silent = true
        )
    }

    fun cancel(context: Context) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_ACTIVE, false)
            .remove(KEY_EVENT_ID)
            .remove(KEY_TITLE)
            .remove(KEY_END_TIME_MS)
            .apply()

        try {
            NotificationManagerCompat.from(context).cancel(NOTIFICATION_ID)
        } catch (_: Exception) {
        }
    }

    private fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                ?: return
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return

        val channel = NotificationChannel(
            CHANNEL_ID,
            CHANNEL_NAME,
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = CHANNEL_DESC
            enableVibration(true)
            setShowBadge(true)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            val soundResId = context.resources.getIdentifier(
                "peers_woodblock",
                "raw",
                context.packageName
            )
            if (soundResId != 0) {
                val soundUri =
                    Uri.parse("android.resource://${context.packageName}/$soundResId")
                val attrs = AudioAttributes.Builder()
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                    .build()
                setSound(soundUri, attrs)
            }
        }
        manager.createNotificationChannel(channel)
    }
}
