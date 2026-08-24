package com.example.namma_stock

import android.content.ContentValues
import android.os.Build
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.namma_stock/download"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveImageToDownloads" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val name = call.argument<String>("name")
                    val mimeType = call.argument<String>("mimeType")

                    if (bytes == null || name.isNullOrBlank() || mimeType.isNullOrBlank()) {
                        result.error("INVALID_ARGUMENT", "Missing save parameters", null)
                        return@setMethodCallHandler
                    }

                    val saved = saveImageToDownloads(bytes, name, mimeType)
                    if (saved) {
                        result.success(true)
                    } else {
                        result.error("SAVE_FAILED", "Unable to save image", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun saveImageToDownloads(imageData: ByteArray, fileName: String, mimeType: String): Boolean {
        return try {
            val resolver = contentResolver
            val contentValues = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    put(MediaStore.MediaColumns.RELATIVE_PATH, "Download/NammaStock")
                    put(MediaStore.Images.Media.IS_PENDING, 1)
                }
            }

            val collection = MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            val itemUri = resolver.insert(collection, contentValues) ?: return false

            resolver.openOutputStream(itemUri)?.use { output ->
                output.write(imageData)
                output.flush()
            } ?: return false

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                contentValues.clear()
                contentValues.put(MediaStore.Images.Media.IS_PENDING, 0)
                resolver.update(itemUri, contentValues, null, null)
            }

            true
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }
}
