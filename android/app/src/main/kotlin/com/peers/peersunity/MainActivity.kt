package com.peers.peersunity

import com.android.installreferrer.api.InstallReferrerClient
import com.android.installreferrer.api.InstallReferrerStateListener
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val REFERRER_CHANNEL = "com.peers.peersunity/install_referrer"
    private val STICKY_CHANNEL = "com.peers.peersunity/speed_collab_sticky_android"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, REFERRER_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "getInstallReferrer") {
                    fetchInstallReferrer(result)
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STICKY_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "show" -> {
                        val eventId = call.argument<String>("event_id") ?: ""
                        val title = call.argument<String>("title") ?: "Speed Collaboration"
                        val endTimeMs = (call.argument<Number>("end_time_ms")?.toLong()) ?: 0L
                        val silent = call.argument<Boolean>("silent") ?: false
                        SpeedCollabStickyHelper.show(
                            context = applicationContext,
                            eventId = eventId,
                            title = title,
                            endTimeMs = endTimeMs,
                            silent = silent
                        )
                        result.success(true)
                    }
                    "cancel" -> {
                        SpeedCollabStickyHelper.cancel(applicationContext)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun fetchInstallReferrer(result: MethodChannel.Result) {
        try {
            val referrerClient = InstallReferrerClient.newBuilder(this).build()
            referrerClient.startConnection(object : InstallReferrerStateListener {
                override fun onInstallReferrerSetupFinished(responseCode: Int) {
                    when (responseCode) {
                        InstallReferrerClient.InstallReferrerResponse.OK -> {
                            try {
                                val response = referrerClient.installReferrer
                                val referrerUrl = response.installReferrer
                                referrerClient.endConnection()
                                result.success(referrerUrl)
                            } catch (e: Exception) {
                                try { referrerClient.endConnection() } catch (_: Exception) {}
                                result.success(null)
                            }
                        }
                        else -> {
                            try { referrerClient.endConnection() } catch (_: Exception) {}
                            result.success(null)
                        }
                    }
                }

                override fun onInstallReferrerServiceDisconnected() {
                    // Connection lost
                }
            })
        } catch (e: Exception) {
            result.success(null)
        }
    }
}

