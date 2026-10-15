package com.peers.peersunity

import com.android.installreferrer.api.InstallReferrerClient
import com.android.installreferrer.api.InstallReferrerStateListener
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val REFERRER_CHANNEL = "com.peers.peersunity/install_referrer"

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

