package com.example.flutter_sms

import android.annotation.TargetApi
import android.app.Activity
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.telephony.SmsManager
import android.util.Log
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class FlutterSmsPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
    private lateinit var mChannel: MethodChannel
    private var activity: Activity? = null
    private val REQUEST_CODE_SEND_SMS = 205

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        setupCallbackChannels(flutterPluginBinding.binaryMessenger)
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        teardown()
    }

    private fun setupCallbackChannels(messenger: BinaryMessenger) {
        mChannel = MethodChannel(messenger, "flutter_sms")
        mChannel.setMethodCallHandler(this)
    }

    private fun teardown() {
        mChannel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "sendSMS" -> {
                if (!canSendSMS()) {
                    result.error(
                        "device_not_capable",
                        "The current device is not capable of sending text messages.",
                        "A device may be unable to send messages if it does not support messaging or if it is not currently configured to send messages. This only applies to the ability to send text messages via iMessage, SMS, and MMS."
                    )
                    return
                }

                val message: String = call.argument("message")!!
                val rawRecipients: Any = call.argument<Any>("recipients")!!
               val recipients: List<String> = when (rawRecipients) {
                   is List<*> -> rawRecipients.map { it.toString() }
                   else -> rawRecipients.toString().split(";", ",").map { it.trim() }.filter { it.isNotEmpty() }
               }
                val sendDirect: Boolean = call.argument("sendDirect")!!

                if (sendDirect) {
                    try {
                        val smsManager = SmsManager.getDefault()
                        val ctx = activity?.applicationContext
                        if (ctx == null) {
                            result.error("SMS Failed", "App is not in the foreground", null)
                            return
                        }
                        val parts = smsManager.divideMessage(message)
                        val total = recipients.size * parts.size
                        val action = "com.example.flutter_sms.SMS_SENT_" + System.currentTimeMillis()
                        val handler = android.os.Handler(android.os.Looper.getMainLooper())
                        var received = 0
                        var failure: String? = null
                        var finished = false
                        var registered: android.content.BroadcastReceiver? = null

                        fun describe(code: Int): String = when (code) {
                            SmsManager.RESULT_ERROR_GENERIC_FAILURE -> "Carrier or SIM refused the message (check load and signal)"
                            SmsManager.RESULT_ERROR_NO_SERVICE -> "No cellular service"
                            SmsManager.RESULT_ERROR_NULL_PDU -> "Invalid message"
                            SmsManager.RESULT_ERROR_RADIO_OFF -> "Radio is off (airplane mode?)"
                            else -> "Error code " + code
                        }

                        fun complete() {
                            if (finished) return
                            finished = true
                            handler.removeCallbacksAndMessages(null)
                            try {
                                registered?.let { ctx.unregisterReceiver(it) }
                            } catch (e: Exception) {
                            }
                            val f = failure
                            if (f == null) {
                                result.success("SMS Sent!")
                            } else {
                                result.error("SMS Failed", f, null)
                            }
                        }

                        val rcv = object : android.content.BroadcastReceiver() {
                            override fun onReceive(c: android.content.Context?, intent: android.content.Intent?) {
                                if (resultCode != android.app.Activity.RESULT_OK && failure == null) {
                                    failure = describe(resultCode)
                                }
                                received++
                                if (received >= total) complete()
                            }
                        }
                        registered = rcv

                        val filter = android.content.IntentFilter(action)
                        if (android.os.Build.VERSION.SDK_INT >= 33) {
                            ctx.registerReceiver(rcv, filter, android.content.Context.RECEIVER_NOT_EXPORTED)
                        } else {
                            ctx.registerReceiver(rcv, filter)
                        }

                        val sentIntent = android.app.PendingIntent.getBroadcast(
                            ctx,
                            0,
                            android.content.Intent(action).setPackage(ctx.packageName),
                            android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE
                        )

                        // No answer from the phone after 30 s -> report it instead of hanging
                        handler.postDelayed({
                            if (failure == null) failure = "No send confirmation from the phone (timed out)"
                            complete()
                        }, 30000)

                        for (recipient in recipients) {
                            if (parts.size > 1) {
                                val sentIntents = ArrayList<android.app.PendingIntent>()
                                for (i in parts.indices) sentIntents.add(sentIntent)
                                smsManager.sendMultipartTextMessage(recipient, null, parts, sentIntents, null)
                            } else {
                                smsManager.sendTextMessage(recipient, null, message, sentIntent, null)
                            }
                        }
                    } catch (e: Exception) {
                        result.error("SMS Failed", e.message, e.localizedMessage)
                    }
                } else {
                    val intent = Intent(Intent.ACTION_SENDTO).apply {
                        data = Uri.parse("smsto:${recipients.joinToString(",")}")
                        putExtra("sms_body", message)
                    }
                    activity?.startActivity(intent)
                    result.success("SMS App Opened")
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun canSendSMS(): Boolean {
        return activity?.packageManager?.hasSystemFeature(PackageManager.FEATURE_TELEPHONY) == true
    }
}
