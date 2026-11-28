package dev.velubby.oiya

import android.Manifest
import android.app.Activity
import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import kotlin.math.max

class MainActivity : FlutterActivity() {
    private var shot: File? = null
    private var reply: MethodChannel.Result? = null
    private var pending: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "oiya/photos")
            .setMethodCallHandler { call, result ->
                if (call.method == "take") take(result) else result.notImplemented()
            }
    }

    private fun take(result: MethodChannel.Result) {
        if (shot != null || pending != null) {
            result.error("busy", "camera is already open", null)
            return
        }
        if (checkSelfPermission(Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
            pending = result
            requestPermissions(arrayOf(Manifest.permission.CAMERA), REQUEST_CAMERA)
            return
        }
        launch(result)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQUEST_CAMERA) return
        val result = pending ?: return
        pending = null
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            launch(result)
        } else {
            result.error("permission", "camera permission is needed to take a photo", null)
        }
    }

    private fun launch(result: MethodChannel.Result) {
        val dir = File(cacheDir, "captures").apply { mkdirs() }
        val file = File(dir, "${java.util.UUID.randomUUID()}.jpg")
        val uri = Uri.parse("content://$packageName.capture_provider/${file.name}")
        val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE).apply {
            putExtra(MediaStore.EXTRA_OUTPUT, uri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
            clipData = ClipData.newRawUri("", uri)
        }
        shot = file
        reply = result
        try {
            startActivityForResult(intent, REQUEST_TAKE)
        } catch (error: Exception) {
            shot = null
            reply = null
            result.error("unavailable", error.message, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQUEST_TAKE) return
        val file = shot ?: return
        val result = reply
        shot = null
        reply = null
        if (resultCode != Activity.RESULT_OK || !file.exists() || file.length() == 0L) {
            file.delete()
            result?.success(null)
            return
        }
        Thread {
            val saved = try {
                shrink(file)
            } catch (error: Exception) {
                null
            }
            file.delete()
            runOnUiThread { result?.success(saved?.absolutePath) }
        }.start()
    }

    private fun shrink(source: File): File? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(source.path, bounds)
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null

        var sample = 1
        while (max(bounds.outWidth, bounds.outHeight) / (sample * 2) >= MAX_SIDE) sample *= 2
        var bitmap = BitmapFactory.decodeFile(source.path, BitmapFactory.Options().apply {
            inSampleSize = sample
        }) ?: return null

        val longest = max(bitmap.width, bitmap.height)
        if (longest > MAX_SIDE) {
            val scale = MAX_SIDE.toFloat() / longest
            val scaled = Bitmap.createScaledBitmap(
                bitmap,
                (bitmap.width * scale).toInt(),
                (bitmap.height * scale).toInt(),
                true,
            )
            if (scaled !== bitmap) bitmap.recycle()
            bitmap = scaled
        }

        val degrees = when (ExifInterface(source.path).getAttributeInt(
            ExifInterface.TAG_ORIENTATION,
            ExifInterface.ORIENTATION_NORMAL,
        )) {
            ExifInterface.ORIENTATION_ROTATE_90 -> 90f
            ExifInterface.ORIENTATION_ROTATE_180 -> 180f
            ExifInterface.ORIENTATION_ROTATE_270 -> 270f
            else -> 0f
        }
        if (degrees != 0f) {
            val rotated = Bitmap.createBitmap(
                bitmap,
                0,
                0,
                bitmap.width,
                bitmap.height,
                Matrix().apply { postRotate(degrees) },
                true,
            )
            if (rotated !== bitmap) bitmap.recycle()
            bitmap = rotated
        }

        val dir = File(cacheDir, "photos").apply { mkdirs() }
        val out = File(dir, "${System.currentTimeMillis()}.jpg")
        val written = FileOutputStream(out).use { bitmap.compress(Bitmap.CompressFormat.JPEG, 72, it) }
        bitmap.recycle()
        if (!written || out.length() == 0L) {
            out.delete()
            return null
        }
        return out
    }

    companion object {
        private const val REQUEST_TAKE = 41
        private const val REQUEST_CAMERA = 42
        private const val MAX_SIDE = 1600
    }
}
