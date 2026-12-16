package com.example.date_resolver

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import java.util.concurrent.RejectedExecutionException

/**
 * V3.3/V3.4 SAF picker channel (separate from the frozen bridge
 * channel so `BridgeChannelHandler` and Gallery Share stay untouched).
 * `pickFolder` (V3.3) launches ACTION_OPEN_DOCUMENT_TREE and scans
 * top-level children; `pickFiles` (V3.4) launches ACTION_OPEN_DOCUMENT
 * multi-pick (see [DocumentPickHelper]). Both then run the exact bridge
 * enrichment chain on one background thread so items get format
 * sniffing, EXIF anchoring, raw dates and thumbnails for free.
 * Replies success(null) when the user cancels. URIs/names are never
 * logged. Originals stay read-only.
 */
class FolderPickerChannel(
    private val activity: Activity,
    private val appContext: Context,
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME = "com.example.date_resolver/folder"
        const val REQUEST_CODE = 7331
        const val REQUEST_CODE_FILES = 7332
        private const val ERR_PICKER_BUSY = "ERR_FOLDER_PICKER_BUSY"
        private const val ERR_PICKER_UNAVAILABLE = "ERR_FOLDER_PICKER_UNAVAILABLE"
        private const val ERR_SCAN_FAILED = "ERR_FOLDER_SCAN_FAILED"
    }

    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null

    @Volatile
    private var disposed = false

    @Volatile
    private var pendingResult: MethodChannel.Result? = null

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL_NAME).apply {
            setMethodCallHandler(this@FolderPickerChannel)
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pickFolder" -> launchPicker(result, DocumentPickHelper.folderIntent(), REQUEST_CODE)
            "pickFiles" -> launchPicker(result, DocumentPickHelper.filesIntent(), REQUEST_CODE_FILES)
            else -> result.notImplemented()
        }
    }

    private fun launchPicker(result: MethodChannel.Result, intent: Intent, code: Int) {
        if (pendingResult != null) {
            result.error(ERR_PICKER_BUSY, "Picker already open", null)
            return
        }
        pendingResult = result
        try {
            activity.startActivityForResult(intent, code)
        } catch (_: ActivityNotFoundException) {
            pendingResult = null
            result.error(ERR_PICKER_UNAVAILABLE, "No picker available", null)
        } catch (_: Exception) {
            pendingResult = null
            result.error(ERR_PICKER_UNAVAILABLE, "Could not open picker", null)
        }
    }

    /** Forwarded from MainActivity.onActivityResult. False = not ours. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE && requestCode != REQUEST_CODE_FILES) return false
        val result = pendingResult
        pendingResult = null
        if (result == null) return true
        val ok = resultCode == Activity.RESULT_OK
        if (!ok) {
            if (!disposed) result.success(null) // User cancelled picker.
            return true
        }
        if (requestCode == REQUEST_CODE) handleFolderResult(data, result)
        else handleFilesResult(data, result)
        return true
    }

    private fun handleFolderResult(data: Intent?, result: MethodChannel.Result) {
        val treeUri = data?.data
        if (treeUri == null) {
            if (!disposed) result.success(null)
            return
        }
        DocumentPickHelper.takePersistableSafely(activity, data, treeUri)
        runInBackground(result, "Failed to scan folder") {
            val scan = FolderScanner.scan(appContext, treeUri)
            val entries = FolderScanner.toEntries(treeUri, scan.candidates)
            val resolved = DocumentPickHelper.enrichAll(appContext, entries)
            mapOf("items" to resolved, "totalFound" to scan.totalFound,
                "truncated" to scan.isTruncated)
        }
    }

    private fun handleFilesResult(data: Intent?, result: MethodChannel.Result) {
        val uris = DocumentPickHelper.extractUris(data)
        if (uris.isEmpty()) {
            if (!disposed) result.success(null)
            return
        }
        uris.forEach { DocumentPickHelper.takePersistableSafely(activity, data, it) }
        runInBackground(result, "Failed to process selection") {
            val raw = DocumentPickHelper.collectPicked(appContext, uris)
            val prepared = DocumentPickHelper.preparePicked(raw)
            val entries = DocumentPickHelper.toEntries(prepared.picked)
            val resolved = DocumentPickHelper.enrichAll(appContext, entries)
            mapOf("items" to resolved, "totalFound" to prepared.totalFound,
                "truncated" to prepared.isTruncated)
        }
    }

    private fun runInBackground(
        result: MethodChannel.Result,
        failMessage: String,
        block: () -> Map<String, Any?>,
    ) {
        try {
            executor.execute {
                try {
                    val payload = block()
                    mainHandler.post { if (!disposed) result.success(payload) }
                } catch (_: OutOfMemoryError) {
                    mainHandler.post {
                        if (!disposed) result.error(ERR_SCAN_FAILED, "Out of memory", null)
                    }
                } catch (_: Exception) {
                    mainHandler.post {
                        if (!disposed) result.error(ERR_SCAN_FAILED, failMessage, null)
                    }
                }
            }
        } catch (_: RejectedExecutionException) {
            result.error(ERR_SCAN_FAILED, "Ingest unavailable", null)
        }
    }

    fun dispose() {
        disposed = true
        pendingResult = null
        channel?.setMethodCallHandler(null)
        channel = null
        executor.shutdown()
    }
}
