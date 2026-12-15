package com.example.date_resolver

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.ImageDecoder
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Build
import android.util.Log
import java.io.File
import java.io.FileOutputStream

object ImageDecodeHelper {
    private const val TAG = "ImageDecodeHelper"
    private const val MAX_DIMENSION = 4096

    @Volatile
    var lastError: String? = null

    fun decodeSafely(context: Context, uri: Uri): Bitmap? {
        lastError = null
        val resolver = context.contentResolver
        val tempRaw = File(
            context.cacheDir,
            "raw_${System.currentTimeMillis()}_${Thread.currentThread().id}.tmp",
        )

        try {
            val copied = resolver.openInputStream(uri)?.use { input ->
                FileOutputStream(tempRaw).use { output ->
                    input.copyTo(output) > 0L
                }
            } ?: false

            if (!copied || tempRaw.length() <= 0L) {
                lastError = "Cannot copy URI bytes to temp file"
                return null
            }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                try {
                    val source = ImageDecoder.createSource(tempRaw)
                    val drawable = ImageDecoder.decodeDrawable(source) { decoder, info, _ ->
                        decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                        decoder.setOnPartialImageListener { true }
                        val width = info.size.width
                        val height = info.size.height
                        if (width > MAX_DIMENSION || height > MAX_DIMENSION) {
                            decoder.setTargetSampleSize(
                                calculateInSampleSize(width, height, MAX_DIMENSION),
                            )
                        }
                    }
                    return drawableToBitmap(drawable)
                } catch (oom: OutOfMemoryError) {
                    lastError = "Out of memory while decoding image"
                    Log.e(TAG, "decodeSafely out of memory", oom)
                    return null
                } catch (e: Exception) {
                    Log.w(TAG, "ImageDecoder on file failed: ${e.message}")
                }
            }

            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(tempRaw.absolutePath, bounds)

            val decodeOptions = BitmapFactory.Options().apply {
                inSampleSize = calculateInSampleSize(bounds.outWidth, bounds.outHeight, MAX_DIMENSION)
                inJustDecodeBounds = false
            }
            val bmp = BitmapFactory.decodeFile(tempRaw.absolutePath, decodeOptions)
            if (bmp != null) return bmp

            lastError = "Decoders could not parse file bytes"
            return null
        } catch (oom: OutOfMemoryError) {
            lastError = "Out of memory while decoding image"
            Log.e(TAG, "decodeSafely out of memory", oom)
            return null
        } catch (e: Exception) {
            lastError = e.message ?: "Decode exception"
            Log.e(TAG, "decodeSafely failed", e)
            return null
        } finally {
            if (tempRaw.exists()) tempRaw.delete()
        }
    }

    private fun drawableToBitmap(drawable: Drawable): Bitmap {
        if (drawable is BitmapDrawable && drawable.bitmap != null) {
            val bmp = drawable.bitmap
            if (bmp.config != Bitmap.Config.HARDWARE) {
                return bmp
            }
        }
        val width = drawable.intrinsicWidth.coerceAtLeast(1)
        val height = drawable.intrinsicHeight.coerceAtLeast(1)
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, canvas.width, canvas.height)
        drawable.draw(canvas)
        return bitmap
    }

    private fun calculateInSampleSize(width: Int, height: Int, maxDim: Int): Int {
        var inSampleSize = 1
        if (height > maxDim || width > maxDim) {
            val halfHeight = height / 2
            val halfWidth = width / 2
            while ((halfHeight / inSampleSize) >= maxDim || (halfWidth / inSampleSize) >= maxDim) {
                inSampleSize *= 2
            }
        }
        return inSampleSize
    }
}