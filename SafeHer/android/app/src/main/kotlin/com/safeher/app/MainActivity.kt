package com.safeher.app

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.telephony.SmsManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Native side of SafeHer: silent SMS sending and a real outgoing call.
 * Both are called from lib/services/native_bridge.dart.
 */
class MainActivity : FlutterActivity() {

    private val channelName = "com.safeher.app/native"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "sendSms" -> {
                        val number = call.argument<String>("number")
                        val message = call.argument<String>("message")
                        if (number.isNullOrBlank() || message.isNullOrEmpty()) {
                            result.error("bad_args", "Number or message is missing", null)
                        } else {
                            try {
                                sendSms(number, message)
                                result.success(true)
                            } catch (e: Exception) {
                                result.error("sms_failed", e.message ?: "SMS failed", null)
                            }
                        }
                    }

                    "directCall" -> {
                        val number = call.argument<String>("number")
                        if (number.isNullOrBlank()) {
                            result.error("bad_args", "Number is missing", null)
                        } else {
                            try {
                                val intent = Intent(Intent.ACTION_CALL, Uri.parse("tel:" + number))
                                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                startActivity(intent)
                                result.success(true)
                            } catch (e: Exception) {
                                result.error("call_failed", e.message ?: "Call failed", null)
                            }
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    /** Sends the SOS message silently, splitting it when it is longer than 160 chars. */
    private fun sendSms(number: String, message: String) {
        val smsManager: SmsManager = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            applicationContext.getSystemService(SmsManager::class.java)
        } else {
            @Suppress("DEPRECATION")
            SmsManager.getDefault()
        }
        val parts = smsManager.divideMessage(message)
        if (parts.size > 1) {
            smsManager.sendMultipartTextMessage(number, null, parts, null, null)
        } else {
            smsManager.sendTextMessage(number, null, message, null, null)
        }
    }
}
