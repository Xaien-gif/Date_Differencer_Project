package com.example.date_resolver

import android.content.Context

/**
 * V2.5 Part 2 batch delegation. ImageExporter stays 100% untouched:
 * photo items run through it one at a time (preserving its exact
 * behaviour), video items run through the lossless VideoExporter.
 * Order, counts, log shape and progress match the pre-V2.5 contract.
 */
object MixedExportRunner {
    fun exportBatch(
        context: Context,
        targetFolderName: String,
        items: List<Map<String, Any?>>,
        onProgress: ((current: Int, total: Int) -> Unit)? = null,
    ): Map<String, Any?> {
        val folder = targetFolderName.trim().ifEmpty { "DateResolver" }
        val logs = ArrayList<Map<String, Any?>>(items.size)
        var succeeded = 0; var warning = 0; var failed = 0

        items.forEachIndexed { index, raw ->
            val isVideo = (raw["isVideo"] as? Boolean) ?: false
            val log: Map<String, Any?> = if (isVideo) {
                VideoExporter.exportSingle(context, folder, raw).toMap()
            } else {
                val res = ImageExporter.exportBatch(context, folder, listOf(raw))
                @Suppress("UNCHECKED_CAST")
                (res["fileLogs"] as? List<Map<String, Any?>>)?.firstOrNull()
                    ?: mapOf(
                        "originalName" to (raw["originalName"] as? String ?: ""),
                        "targetName" to (raw["targetName"] as? String ?: ""),
                        "status" to "failed", "errorCode" to "ERR_EXPORT_FAILED",
                        "reason" to "Image export produced no log",
                    )
            }
            logs.add(log)
            when (log["status"] as? String) {
                "success" -> succeeded++; "warning" -> warning++; else -> failed++
            }
            onProgress?.invoke(index + 1, items.size)
        }

        return mapOf(
            "succeededCount" to succeeded,
            "warningCount" to warning,
            "failedCount" to failed,
            "fileLogs" to logs,
        )
    }
}
