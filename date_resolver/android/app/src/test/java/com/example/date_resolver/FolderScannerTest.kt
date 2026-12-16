package com.example.date_resolver

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** V3.3: pure folder-scan pipeline (top-level only, cap 300, Q4/Q5). */
class FolderScannerTest {

    private fun cand(id: String, name: String, mime: String?) =
        FolderCandidate(id, name, mime)

    @Test
    fun prepareDropsDirectoriesAndUnsupported() {
        val result = FolderScanner.prepare(
            listOf(
                cand("d1", "Subfolder", "vnd.android.document/directory"),
                cand("f1", "photo.jpg", "image/jpeg"),
                cand("f2", "notes.txt", "text/plain"),
                cand("f3", "clip.mp4", "video/mp4"),
            ),
        )
        // Sorted by displayName: clip.mp4 before photo.jpg.
        assertEquals(listOf("f3", "f1"), result.candidates.map { it.documentId })
        assertEquals(2, result.totalFound)
        assertFalse(result.isTruncated)
    }

    @Test
    fun prepareDedupesByDocumentIdKeepingFirst() {
        val result = FolderScanner.prepare(
            listOf(
                cand("dup", "first.jpg", "image/jpeg"),
                cand("dup", "second.jpg", "image/jpeg"),
                cand("other", "third.jpg", "image/jpeg"),
            ),
        )
        assertEquals(
            listOf("first.jpg", "third.jpg"),
            result.candidates.map { it.displayName },
        )
    }

    @Test
    fun prepareSortsByNameLowercaseThenDocumentId() {
        // Q4: (displayName lowercase, documentId) before incomingOrder.
        val result = FolderScanner.prepare(
            listOf(
                cand("id-b", "b.jpg", "image/jpeg"),
                cand("id-2", "A.jpg", "image/jpeg"),
                cand("id-1", "a.jpg", "image/jpeg"),
                cand("id-c", "C.jpg", "image/jpeg"),
            ),
        )
        assertEquals(
            listOf("id-1", "id-2", "id-b", "id-c"),
            result.candidates.map { it.documentId },
        )
    }

    @Test
    fun prepareCapsAt300WithPreCapTotal() {
        val raw = (0 until 305).map { i ->
            cand("id-%03d".format(i), "f%03d.jpg".format(i), "image/jpeg")
        }
        val result = FolderScanner.prepare(raw)
        assertEquals(FolderScanner.MAX_FOLDER_ITEMS, result.candidates.size)
        assertEquals(300, result.candidates.size)
        assertEquals(305, result.totalFound)
        assertTrue(result.isTruncated)
    }

    @Test
    fun mimeWhitelistDecidesWhenInformative() {
        assertTrue(FolderScanner.isSupportedMedia("image/jpeg", "x.bin"))
        assertTrue(FolderScanner.isSupportedMedia("IMAGE/PNG", null))
        assertTrue(FolderScanner.isSupportedMedia("video/quicktime", "x"))
        assertTrue(FolderScanner.isSupportedMedia("video/x-matroska", "x.mkv"))
        // Informative but unsupported MIME loses even with a media name.
        assertFalse(FolderScanner.isSupportedMedia("application/pdf", "photo.jpg"))
        assertFalse(FolderScanner.isSupportedMedia("image/tiff", "photo.tiff"))
        assertFalse(FolderScanner.isSupportedMedia("video/ogg", "clip.ogv"))
    }

    @Test
    fun extensionFallbackOnlyForNullOrOctetStream() {
        assertTrue(FolderScanner.isSupportedMedia(null, "photo.JPG"))
        assertTrue(FolderScanner.isSupportedMedia(" ", "photo.heic"))
        assertTrue(FolderScanner.isSupportedMedia("application/octet-stream", "clip.mp4"))
        assertTrue(FolderScanner.isSupportedMedia("application/octet-stream", "movie.MOV"))
        assertTrue(FolderScanner.isSupportedMedia(null, "anim.webp"))
        assertFalse(FolderScanner.isSupportedMedia(null, "notes.txt"))
        assertFalse(FolderScanner.isSupportedMedia(null, "noextension"))
        assertFalse(FolderScanner.isSupportedMedia("application/octet-stream", "data.bin"))
    }
}
