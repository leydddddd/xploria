package com.example.xplorias

import android.app.Activity
import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.provider.Settings
import android.util.Log
import androidx.documentfile.provider.DocumentFile
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
	private val CHANNEL = "com.xplorias/storage"
	private val REQUEST_CODE_PICK_DIR = 1001
	private var pendingResult: MethodChannel.Result? = null

	override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)

		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
			.setMethodCallHandler { call, result ->
				when (call.method) {
					"saveFileToDownloads" -> {
						val filename = call.argument<String>("filename") ?: "file.txt"
						val content = call.argument<String>("content") ?: ""
						val mimeType = call.argument<String>("mimeType") ?: "text/plain"
						try {
							val uriString = saveToDownloads(filename, content.toByteArray(), mimeType)
							result.success(uriString)
						} catch (e: Exception) {
							result.error("SAVE_FAILED", e.message, null)
						}
					}
				
					"pickDirectory" -> {
						if (pendingResult != null) {
							result.error("ALREADY_PENDING", "Another request is pending", null)
							return@setMethodCallHandler
						}
						pendingResult = result
						try {
							val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
							intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
							startActivityForResult(intent, REQUEST_CODE_PICK_DIR)
						} catch (e: Exception) {
							pendingResult = null
							result.error("PICK_FAILED", e.message, null)
						}
					}
					"saveFileToTree" -> {
						val treeUriStr = call.argument<String>("treeUri")
						val filename = call.argument<String>("filename") ?: "file.txt"
						val content = call.argument<String>("content") ?: ""
						val mimeType = call.argument<String>("mimeType") ?: "text/plain"
						try {
							if (treeUriStr == null) throw Exception("treeUri required")
							val uriString = saveToTree(treeUriStr, filename, content.toByteArray(), mimeType)
							result.success(uriString)
						} catch (e: Exception) {
							result.error("SAVE_TREE_FAILED", e.message, null)
						}
					}
					else -> result.notImplemented()
				}
			}
	}

	override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
		super.onActivityResult(requestCode, resultCode, data)
		if (requestCode == REQUEST_CODE_PICK_DIR) {
			val res = pendingResult
			pendingResult = null
			if (resultCode == Activity.RESULT_OK && data != null) {
				val treeUri = data.data
				if (treeUri != null) {
					try {
						val takeFlags = (Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
						contentResolver.takePersistableUriPermission(treeUri, takeFlags)
						res?.success(treeUri.toString())
					} catch (e: Exception) {
						res?.error("PERSIST_FAILED", e.message, null)
					}
				} else {
					res?.success(null)
				}
			} else {
				res?.success(null)
			}
		}
	}

	private fun saveToTree(treeUriStr: String, filename: String, bytes: ByteArray, mimeType: String): String? {
		val treeUri = Uri.parse(treeUriStr)
		val pickedDir = DocumentFile.fromTreeUri(this, treeUri)
			?: throw Exception("Invalid tree URI")

		val newFile = pickedDir.createFile(mimeType, filename)
			?: throw Exception("Failed to create file in picked directory")

		applicationContext.contentResolver.openOutputStream(newFile.uri).use { out ->
			out?.write(bytes) ?: throw Exception("Failed to open output stream")
		}

		return newFile.uri.toString()
	}

	private fun saveToDownloads(filename: String, bytes: ByteArray, mimeType: String): String? {
		// Use MediaStore on Android Q+ (API 29+)
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
			val contentValues = ContentValues().apply {
				put(MediaStore.MediaColumns.DISPLAY_NAME, filename)
				put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
				put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
			}

			val resolver = applicationContext.contentResolver
			val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, contentValues)
				?: throw Exception("Failed to create MediaStore entry")

			resolver.openOutputStream(uri).use { out ->
				out?.write(bytes) ?: throw Exception("Failed to open output stream")
			}

			return uri.toString()
		} else {
			// Fallback for older devices: write directly to public Downloads
			val downloads = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
			if (!downloads.exists()) downloads.mkdirs()
			val file = File(downloads, filename)
			file.outputStream().use { it.write(bytes) }
			return file.absolutePath
		}
	}
}
