package com.example.date_resolver

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import java.util.concurrent.RejectedExecutionException

/**
 * V3.3 folder picker channel (separate from the frozen bridge channel
 * so `BridgeChannelHandler` and Gallery Share stay untouched).
 * Launches ACTION_OPEN_DOCUMENT_TREE, scans top-level children on one
 * background thread, then runs the exact bridge enrichment chain
 * (MediaStoreResolver -> VideoIntakeHelper -> MetadataSniffer) so
 * folder items get format sniffing, EXIF anchoring, raw dates and
 * thumbnails for free. Replies success(null) when the user cancels.
 * URIs/names are never logged. Originals stay read-only.
 */
class FolderPickerChannel(
    private val activity: Activity,
    private val appContext: Context,
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME = "com.example.date_resolver/folder"
        const val REQUEST_CODE = 7331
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
            "pickFolder" -> pickFolder(result)
            else -> result.notImplemented()
        }
    }

    private fun pickFolder(result: MethodChannel.Result) {
        if (pendingResult != null) {
            result.error(ERR_PICKER_BUSY, "Folder picker already open", null)
            return
        }
        pendingResult = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            addFlags(Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
        }
        try {
            activity.startActivityForResult(intent, REQUEST_CODE)
        } catch (_: ActivityNotFoundException) {
            pendingResult = null
            result.error(ERR_PICKER_UNAVAILABLE, "No folder picker available", null)
        } catch (_: Exception) {
            pendingResult = null
            result.error(ERR_PICKER_UNAVAILABLE, "Could not open folder picker", null)
        }
    }

    /** Forwarded from MainActivity.onActivityResult. False = not ours. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val result = pendingResult
        pendingResult = null
        if (result == null) return true
        val treeUri = if (resultCode == Activity.RESULT_OK) data?.data else null
        if (treeUri == null) {
            if (!disposed) result.success(null) // User cancelled picker.
            return true
        }
        // Persistable grant only needs to survive a long-idle Dry Run
        // preview; third-party providers may refuse it — never crash.
        try {
            if (data != null &&
                (data.flags and Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION) != 0
            ) {
                activity.contentResolver.takePersistableUriPermission(
                    treeUri, Intent.FLAG_GRANT_READ_URI_PERMISSION,
                )
            }
        } catch (_: SecurityException) {
            // Provider refused persistence: session grant still applies.
        } catch (_: Exception) {
            // Best-effort only; scanning continues either way.
        }
        scanAndResolve(treeUri, result)
        return true
    }

    private fun scanAndResolve(treeUri: Uri, result: MethodChannel.Result) {
        try {
            executor.execute {
                try {
                    val scan = FolderScanner.scan(appContext, treeUri)
                    val entries = FolderScanner.toEntries(treeUri, scan.candidates)
                    val resolved = MetadataSniffer.enrich(
                        appContext,
                        VideoIntakeHelper.enrich(
                            appContext,
                            MediaStoreResolver.resolveAll(appContext, entries),
                        ),
                    )
                    val payload = mapOf(
                        "items" to resolved,
                        "totalFound" to scan.totalFound,
                        "truncated" to scan.isTruncated,
                    )
                    mainHandler.post { if (!disposed) result.success(payload) }
                } catch (_: OutOfMemoryError) {
                    mainHandler.post {
                        if (!disposed) {
                            result.error(ERR_SCAN_FAILED, "Out of memory while scanning folder", null)
                        }
                    }
                } catch (_: Exception) {
                    mainHandler.post {
                        if (!disposed) {
                            result.error(ERR_SCAN_FAILED, "Failed to scan folder", null)
                        }
                    }
                }
            }
        } catch (_: RejectedExecutionException) {
            result.error(ERR_SCAN_FAILED, "Folder scanner unavailable", null)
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
