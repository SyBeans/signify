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
                        for (recipient in recipients) {
                            val parts = smsManager.divideMessage(message)
                           if (parts.size > 1) {
                               smsManager.sendMultipartTextMessage(recipient, null, parts, null, null)
                           } else {
                               smsManager.sendTextMessage(recipient, null, message, null, null)
                           }
                        }
                        result.success("SMS Sent!")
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
