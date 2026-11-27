package com.peers.peersunity

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Native FCM broadcast listener for Speed Collaboration live start/end pushes.
 *
 * Ensures that even when the app is terminated or in Doze/background, a
 * high-priority data-only FCM (`speed_collaboration_live` / `speed_collaboration_ended`)
 * immediately displays or dismisses the custom RemoteViews sticky notification
 * without waiting for the Flutter background isolate to boot.
 */
class SpeedCollabFcmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val extras = intent?.extras ?: return
        val type = (
            extras.getString("type")
                ?: extras.getString("notification_type")
                ?: extras.getString("event_type")
                ?: ""
            ).trim().lowercase()

        if (type.isEmpty()) return

        if (LIVE_END_TYPES.contains(type)) {
            SpeedCollabStickyHelper.cancel(context.applicationContext)
            return
        }

        if (LIVE_START_TYPES.contains(type)) {
            val eventId = (
                extras.getString("event_id")
                    ?: extras.getString("eventId")
                    ?: extras.getString("id")
                    ?: ""
                ).trim()
            val title = (
                extras.getString("event_title")
                    ?: extras.getString("title")
                    ?: "Speed Collaboration"
                ).trim()
            val endTimeRaw = extras.getString("end_time")
                ?: extras.getString("scheduled_end_time")
                ?: extras.getString("endTime")
            val endTimeMs = SpeedCollabStickyHelper.parseEndTimeMs(endTimeRaw)

            SpeedCollabStickyHelper.show(
                context = context.applicationContext,
                eventId = eventId,
                title = title,
                endTimeMs = endTimeMs,
                silent = false
            )
        }
    }

    companion object {
        private val LIVE_START_TYPES = setOf(
            "speed_collaboration_live",
            "speed_collab_live_start",
            "speed_networking_live",
            "speed_networking_live_start"
        )
        private val LIVE_END_TYPES = setOf(
            "speed_collaboration_ended",
            "speed_collab_live_end",
            "speed_networking_ended",
            "speed_networking_live_end"
        )
    }
}
