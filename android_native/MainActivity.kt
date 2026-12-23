package com.bashar.gifts

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "com.bashar.gifts/whatsapp"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "getInstalledWhatsApps" -> {
                    result.success(getInstalledPackages())
                }
                "sendToWhatsApp" -> {
                    val phone = call.argument<String>("phone") ?: "967773542908"
                    val text = call.argument<String>("text") ?: ""
                    val imagePath = call.argument<String>("imagePath")
                    val targetPkg = call.argument<String>("packageName")

                    try {
                        val installed = getInstalledPackages()
                        if (installed.isEmpty()) {
                            result.error("NO_WHATSAPP", "واتساب وواتساب الأعمال غير مثبتين على الجهاز", null)
                            return@setMethodCallHandler
                        }

                        val chosenPkg = if (!targetPkg.isNullOrBlank() && installed.contains(targetPkg)) {
                            targetPkg
                        } else {
                            installed.first()
                        }

                        val intent = Intent(Intent.ACTION_SEND).apply {
                            setPackage(chosenPkg)
                            putExtra("jid", "$phone@s.whatsapp.net")
                            putExtra(Intent.EXTRA_TEXT, text)
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }

                        if (!imagePath.isNullOrBlank()) {
                            val file = File(imagePath)
                            if (file.exists()) {
                                val uri: Uri = FileProvider.getUriForFile(
                                    this,
                                    "${applicationContext.packageName}.fileprovider",
                                    file
                                )
                                intent.type = "image/*"
                                intent.putExtra(Intent.EXTRA_STREAM, uri)
                                intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                for (pkg in installed) {
                                    grantUriPermission(pkg, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                }
                            } else {
                                intent.type = "text/plain"
                            }
                        } else {
                            intent.type = "text/plain"
                        }

                        startActivity(intent)
                        result.success(chosenPkg)
                    } catch (e: Exception) {
                        result.error("SEND_FAILED", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun getInstalledPackages(): List<String> {
        val candidates = listOf("com.whatsapp", "com.whatsapp.w4b")
        return candidates.filter { pkg ->
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    packageManager.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(0))
                } else {
                    @Suppress("DEPRECATION")
                    packageManager.getPackageInfo(pkg, 0)
                }
                true
            } catch (_: Exception) {
                false
            }
        }
    }
}
