package com.example.myportofolio_mobile

import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "myportofolio/signing")
            .setMethodCallHandler { call, result ->
                if (call.method == "sha1") {
                    try {
                        result.success(signingSha1())
                    } catch (e: Exception) {
                        result.error("sha1_failed", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    /** SHA-1 sertifikat yang menandatangani APK ini (format AA:BB:CC:...). */
    @Suppress("DEPRECATION")
    private fun signingSha1(): String {
        val bytes: ByteArray = if (Build.VERSION.SDK_INT >= 28) {
            val info = packageManager.getPackageInfo(
                packageName,
                PackageManager.GET_SIGNING_CERTIFICATES,
            )
            info.signingInfo!!.apkContentsSigners[0].toByteArray()
        } else {
            val info = packageManager.getPackageInfo(
                packageName,
                PackageManager.GET_SIGNATURES,
            )
            info.signatures!![0].toByteArray()
        }
        val digest = MessageDigest.getInstance("SHA-1").digest(bytes)
        return digest.joinToString(":") { "%02X".format(it) }
    }
}
