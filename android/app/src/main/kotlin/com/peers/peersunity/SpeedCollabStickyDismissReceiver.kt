package com.peers.peersunity

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Re-pins the Speed Collaboration LIVE sticky notification silently if a user
 * swipes it away on Android 14+ while the event is still running.
 */
class SpeedCollabStickyDismissReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        SpeedCollabStickyHelper.repostIfStillLive(context.applicationContext)
    }
}
