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
    private val onExitToHome: () -> Unit = {},
    private val onOpenGallery: () -> Unit = {},
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME = "com.example.date_resolver/bridge"
        private const val ERR_RESOLVE_FAILED = "ERR_RESOLVE_FAILED"
        private const val ERR_DECODE_FAILED = "ERR_DECODE_FAILED"
        private const val ERR_EXPORT_FAILED = "ERR_EXPORT_FAILED"
        private const val ERR_INVALID_ARGS = "ERR_INVALID_ARGS"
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
            "exportItems" -> executeExport(call, result)
            "exitToHome" -> {
                onExitToHome()
                result.success(null)
            }
            "openGallery" -> {
                onOpenGallery()
                result.success(null)
            }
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
                val resolved = MetadataSniffer.enrich(appContext, VideoIntakeHelper.enrich(appContext, MediaStoreResolver.resolveAll(appContext, snapshot)))
                mainHandler.post { if (!disposed) result.success(resolved) }
            } catch (oom: OutOfMemoryError) {
                mainHandler.post {
                    if (!disposed) {
                        result.error(ERR_RESOLVE_FAILED, "Out of memory while resolving shared items", null)
                    }
                }
            } catch (_: Exception) {
                mainHandler.post {
                    if (!disposed) {
                        result.error(ERR_RESOLVE_FAILED, "Failed to resolve shared items", null)
                    }
                }
            }
        }
    }

    @Suppress("UNCHECKED_CAST")
    private fun executeExport(call: MethodCall, result: MethodChannel.Result) {
        val folderName = call.argument<String>("targetFolderName") ?: "DateResolver"
        val rawItems = call.argument<List<Map<String, Any?>>>("items")
        if (rawItems.isNullOrEmpty()) {
            result.error(ERR_INVALID_ARGS, "No items provided for export", null)
            return
        }

        executor.execute {
            try {
                val exportResult = MixedExportRunner.exportBatch(
                    appContext,
                    folderName,
                    rawItems,
                ) { current, total ->
                    mainHandler.post {
                        if (!disposed) {
                            channel?.invokeMethod(
                                "onExportProgress",
                                mapOf("current" to current, "total" to total),
                            )
                        }
                    }
                }
                mainHandler.post { if (!disposed) result.success(exportResult) }
            } catch (oom: OutOfMemoryError) {
                // Per-file decode OOMs are caught in ImageDecodeHelper; this guard
                // ensures any other OOM still replies instead of hanging the channel.
                mainHandler.post {
                    if (!disposed) {
                        result.error(ERR_DECODE_FAILED, "Out of memory while exporting", null)
                    }
                }
            } catch (e: Exception) {
                mainHandler.post {
                    if (!disposed) {
                        result.error(ERR_EXPORT_FAILED, e.message ?: "Export batch failed", null)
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