package com.example.headway

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SHARE_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method != SHARE_LINK) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val link = call.argument<String>(ARGUMENT_LINK)
            result.success(link != null && openChooser(link, call.argument<String>(ARGUMENT_SUBJECT)))
        }
    }

    private fun openChooser(link: String, subject: String?): Boolean {
        val send = Intent(Intent.ACTION_SEND).apply {
            type = MIME_TYPE
            putExtra(Intent.EXTRA_TEXT, link)
            if (subject != null) putExtra(Intent.EXTRA_SUBJECT, subject)
        }
        return try {
            startActivity(Intent.createChooser(send, null))
            true
        } catch (error: Exception) {
            false
        }
    }

    private companion object {
        const val ARGUMENT_LINK = "link"
        const val ARGUMENT_SUBJECT = "subject"
        const val MIME_TYPE = "text/plain"
        const val SHARE_CHANNEL = "headway/share"
        const val SHARE_LINK = "shareLink"
    }
}
