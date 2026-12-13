package com.example.date_resolver

import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class BridgeChannelHandler(
    private val appContext: Context,
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME = "com.example.date_resolver/bridge"
        private const val ERR_RESOLVE_FAILED = "ERR_RESOLVE_FAILED"
    }

    private val lock = Any()
    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null
    private var pendingEntries: List<SharedUriEntry> = emptyList()

    @Volatile
    private var disposed = false

    fun attach(messenger: BinaryMessenger, initialIntent: Intent?) {
        channel = MethodChannel(messenger, CHANNEL_NAME).apply {
            setMethodCallHandler(this@BridgeChannelHandler)
        }
        handleIntent(initialIntent, notifyFlutter = false)
    }

    fun handleIntent(intent: Intent?, notifyFlutter: Boolean) {
        val extracted = ShareReceiver.extractSharedUris(appContext, intent)
        if (extracted.isEmpty()) return

        synchronized(lock) {
            pendingEntries = extracted
        }
        if (notifyFlutter && !disposed) {
            mainHandler.post {
                if (!disposed) {
                    channel?.invokeMethod("onSharedMediaReady", mapOf("count" to extracted.size))
                }
            }
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "ping" -> result.success("ok")
            "hasPendingSharedItems" -> {
                val hasItems = synchronized(lock) { pendingEntries.isNotEmpty() }
                result.success(hasItems)
            }
            "getPendingSharedItems" -> resolvePendingItems(result)
            else -> result.notImplemented()
        }
    }

    private fun resolvePendingItems(result: MethodChannel.Result) {
        val snapshot = synchronized(lock) {
            val copy = pendingEntries
            pendingEntries = emptyList()
            copy
        }
        if (snapshot.isEmpty()) {
            result.success(emptyList<Map<String, Any?>>())
            return
        }

        executor.execute {
            try {
                val resolved = MediaStoreResolver.resolveAll(appContext, snapshot)
                mainHandler.post { if (!disposed) result.success(resolved) }
            } catch (_: Exception) {
                mainHandler.post {
                    if (!disposed) {
                        result.error(ERR_RESOLVE_FAILED, "Failed to resolve shared items", null)
                    }
                }
            }
        }
    }

    fun dispose() {
        disposed = true
        channel?.setMethodCallHandler(null)
        channel = null
        executor.shutdown()
    }
}