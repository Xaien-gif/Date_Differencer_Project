package com.example.date_resolver

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.graphics.Matrix
import android.media.ExifInterface
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Build
import android.util.Log
import android.util.LruCache
import java.io.ByteArrayOutputStream

/**
 * V3.2 micro-thumbnails: downsampled JPEG bytes (long edge <= 180px) for one
 * source at a time. Never decodes full-resolution media, recycles every bitmap
 * right after compression, caches only compressed bytes (2MB), returns null
 * (UI fallback icon) on any unreadable/corrupt source. URIs are never logged.
 */
object ThumbnailLoader {
    private const val TAG = "ThumbnailLoader"
    private const val TARGET_PX = 180
    private const val JPEG_QUALITY = 70
    private const val MAX_CACHE_KB = 2 * 1024

    private val cache = object : LruCache<String, ByteArray>(MAX_CACHE_KB) {
        override fun sizeOf(key: String, value: ByteArray): Int =
            (value.size / 1024).coerceAtLeast(1)
    }

    fun loadThumbnail(context: Context, uriString: String?, isVideo: Boolean): ByteArray? {
        if (uriString.isNullOrBlank()) return null
        cache.get(uriString)?.let { return it }
        val uri = try { Uri.parse(uriString) } catch (_: Exception) { return null }
        val bitmap = try {
            if (isVideo) videoBitmap(context, uri) else photoBitmap(context, uri)
        } catch (_: OutOfMemoryError) {
            Log.w(TAG, "Thumbnail out of memory"); null
        } catch (e: Exception) {
            Log.w(TAG, "Thumbnail failed: ${e.message}"); null
        } ?: return null
        return try {
            compressJpeg(bitmap)?.also { cache.put(uriString, it) }
        } catch (_: OutOfMemoryError) {
            Log.w(TAG, "Thumbnail compress out of memory"); null
        } finally {
            bitmap.recycle()
        }
    }

    private fun photoBitmap(context: Context, uri: Uri): Bitmap? {
        decodeViaImageDecoder(context, uri)?.let { return ensureWithinTarget(it) }
        return decodeViaBitmapFactory(context, uri)
    }

    /** Primary: ImageDecoder honours EXIF orientation, samples in-decoder,
     *  and yields the first frame for animated sources. */
    private fun decodeViaImageDecoder(context: Context, uri: Uri): Bitmap? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return null
        return try {
            context.contentResolver.openAssetFileDescriptor(uri, "r")?.use { afd ->
                val source = ImageDecoder.createSource { afd }
                ImageDecoder.decodeBitmap(source) { decoder, info, _ ->
                    decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                    decoder.setOnPartialImageListener { true }
                    val sample = calculateInSampleSize(info.size.width, info.size.height)
                    if (sample > 1) decoder.setTargetSampleSize(sample)
                }
            }
        } catch (_: OutOfMemoryError) {
            Log.w(TAG, "ImageDecoder thumbnail out of memory"); null
        } catch (e: Exception) {
            Log.w(TAG, "ImageDecoder thumbnail failed: ${e.message}"); null
        }
    }

    /** Fallback: bounds-only pass, sampled decode, EXIF rotation applied. */
    private fun decodeViaBitmapFactory(context: Context, uri: Uri): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        context.contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) } ?: return null
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null
        val options = BitmapFactory.Options().apply {
            inSampleSize = calculateInSampleSize(bounds.outWidth, bounds.outHeight)
        }
        val decoded = context.contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, options) } ?: return null
        return ensureWithinTarget(rotateIfNeeded(decoded, readOrientationDegrees(context, uri)))
    }

    private fun readOrientationDegrees(context: Context, uri: Uri): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N) return 0
        return try {
            context.contentResolver.openInputStream(uri)?.use { input ->
                when (ExifInterface(input).getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)) {
                    ExifInterface.ORIENTATION_ROTATE_90 -> 90
                    ExifInterface.ORIENTATION_ROTATE_180 -> 180
                    ExifInterface.ORIENTATION_ROTATE_270 -> 270
                    else -> 0
                }
            } ?: 0
        } catch (_: Exception) { 0 }
    }

    private fun videoBitmap(context: Context, uri: Uri): Bitmap? {
        val retriever = MediaMetadataRetriever()
        try {
            retriever.setDataSource(context, uri)
            val frame = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                retriever.getScaledFrameAtTime(0L, MediaMetadataRetriever.OPTION_CLOSEST_SYNC, TARGET_PX, TARGET_PX)
            } else {
                retriever.getFrameAtTime(0L, MediaMetadataRetriever.OPTION_CLOSEST_SYNC)
            } ?: return null
            val rotation = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION)?.toIntOrNull() ?: 0
            return ensureWithinTarget(rotateIfNeeded(frame, rotation))
        } catch (_: OutOfMemoryError) {
            Log.w(TAG, "Video thumbnail out of memory"); return null
        } catch (e: Exception) {
            Log.w(TAG, "Video thumbnail failed: ${e.message}"); return null
        } finally {
            try { retriever.release() } catch (_: Exception) { /* best-effort */ }
        }
    }

    /** Hard cap: sampled decodes can still land slightly above target. */
    private fun ensureWithinTarget(bitmap: Bitmap): Bitmap {
        val longest = maxOf(bitmap.width, bitmap.height)
        if (longest <= TARGET_PX || longest <= 0) return bitmap
        val scale = TARGET_PX.toFloat() / longest
        val scaled = Bitmap.createScaledBitmap(bitmap, (bitmap.width * scale).toInt().coerceAtLeast(1), (bitmap.height * scale).toInt().coerceAtLeast(1), true)
        if (scaled !== bitmap) bitmap.recycle()
        return scaled
    }

    private fun rotateIfNeeded(bitmap: Bitmap, degrees: Int): Bitmap {
        val turn = ((degrees % 360) + 360) % 360
        if (turn == 0 || bitmap.isRecycled) return bitmap
        val rotated = Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, Matrix().apply { postRotate(turn.toFloat()) }, true)
        if (rotated !== bitmap) bitmap.recycle()
        return rotated
    }

    private fun compressJpeg(bitmap: Bitmap): ByteArray? {
        val out = ByteArrayOutputStream()
        if (!bitmap.compress(Bitmap.CompressFormat.JPEG, JPEG_QUALITY, out)) return null
        return out.toByteArray().takeIf { it.isNotEmpty() }
    }

    /** Power-of-two sample so both edges land near/below [maxDim]; the
     *  ensureWithinTarget cap afterwards guarantees the bound. Pure + testable. */
    internal fun calculateInSampleSize(width: Int, height: Int, maxDim: Int = TARGET_PX): Int {
        if (width <= 0 || height <= 0 || maxDim <= 0) return 1
        var sample = 1
        while (width / (sample * 2) >= maxDim || height / (sample * 2) >= maxDim) sample *= 2
        return sample
    }
}
