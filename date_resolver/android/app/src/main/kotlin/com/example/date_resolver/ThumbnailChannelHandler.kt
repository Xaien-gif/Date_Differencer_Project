package com.example.date_resolver

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import java.util.concurrent.RejectedExecutionException

/**
 * V3.2 thumbnail channel (separate from the frozen bridge channel so
 * `BridgeChannelHandler` stays untouched). One background thread decodes
 * a single <= 180px JPEG at a time; replies are posted to the main thread.
 * Unreadable sources reply success(null) so Dart shows a fallback icon.
 * URIs are never logged.
 */
class ThumbnailChannelHandler(private val appContext: Context) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME = "com.example.date_resolver/thumbnail"
    }

    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null

    @Volatile
    private var disposed = false

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL_NAME).apply {
            setMethodCallHandler(this@ThumbnailChannelHandler)
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getThumbnail" -> executeThumbnail(call, result)
            else -> result.notImplemented()
        }
    }

    private fun executeThumbnail(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("uriString")
        val isVideo = call.argument<Boolean>("isVideo") ?: false
        if (uriString.isNullOrBlank()) {
            result.success(null)
            return
        }
        try {
            executor.execute {
                val bytes = try {
                    ThumbnailLoader.loadThumbnail(appContext, uriString, isVideo)
                } catch (_: Exception) {
                    null
                } catch (_: OutOfMemoryError) {
                    null
                }
                mainHandler.post { if (!disposed) result.success(bytes) }
            }
        } catch (_: RejectedExecutionException) {
            result.success(null)
        }
    }

    fun dispose() {
        disposed = true
        channel?.setMethodCallHandler(null)
        channel = null
        executor.shutdown()
    }
}
