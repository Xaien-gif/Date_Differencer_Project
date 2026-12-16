package com.example.date_resolver

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** V3.4: pure multi-file pick pipeline (Q1 order, Q2 cap, Q3 dedupe). */
class DocumentPickHelperTest {

    private fun doc(uri: String, name: String?, mime: String?) =
        PickedDoc(uri, mime, name)

    @Test
    fun preparePreservesPickOrder() {
        // Q1: user pick order is kept (no name sorting like V3.3 folders).
        val result = DocumentPickHelper.preparePicked(
            listOf(
                doc("content://z", "zebra.jpg", "image/jpeg"),
                doc("content://a", "apple.mp4", "video/mp4"),
                doc("content://m", "middle.png", "image/png"),
            ),
        )
        assertEquals(
            listOf("content://z", "content://a", "content://m"),
            result.picked.map { it.uriString },
        )
        assertEquals(3, result.totalFound)
        assertFalse(result.isTruncated)
    }

    @Test
    fun prepareDedupesIdenticalUrisKeepingFirst() {
        // Q3: identical URIs collapse to the first occurrence.
        val result = DocumentPickHelper.preparePicked(
            listOf(
                doc("content://dup", "first.jpg", "image/jpeg"),
                doc("content://dup", "second.jpg", "image/jpeg"),
                doc("content://other", "third.jpg", "image/jpeg"),
            ),
        )
        assertEquals(
            listOf("first.jpg", "third.jpg"),
            result.picked.map { it.displayName },
        )
        assertEquals(2, result.totalFound)
    }

    @Test
    fun prepareCapsAt300WithPreCapTotal() {
        // Q2: totalFound is the supported, deduped, pre-cap count.
        val raw = (0 until 305).map { i ->
            doc("content://media/$i", "f$i.jpg", "image/jpeg")
        }
        val result = DocumentPickHelper.preparePicked(raw)
        assertEquals(300, result.picked.size)
        assertEquals(305, result.totalFound)
        assertTrue(result.isTruncated)
        assertEquals("content://media/0", result.picked.first().uriString)
        assertEquals("content://media/299", result.picked.last().uriString)
    }

    @Test
    fun prepareDropsUnsupportedAndCountsOnlySupported() {
        val result = DocumentPickHelper.preparePicked(
            listOf(
                doc("content://pdf", "photo.jpg", "application/pdf"),
                doc("content://txt", "notes.txt", "text/plain"),
                doc("content://img", "real.jpg", "image/jpeg"),
            ),
        )
        assertEquals(listOf("content://img"), result.picked.map { it.uriString })
        assertEquals(1, result.totalFound)
        assertFalse(result.isTruncated)
    }

    @Test
    fun prepareExtensionFallbackForNullOrOctetStreamMime() {
        val result = DocumentPickHelper.preparePicked(
            listOf(
                doc("content://a", "clip.mp4", "application/octet-stream"),
                doc("content://b", "photo.jpg", null),
                doc("content://c", "notes.txt", null),
            ),
        )
        assertEquals(
            listOf("content://a", "content://b"),
            result.picked.map { it.uriString },
        )
    }

    @Test
    fun prepareEmptyInputIsEmptyNotTruncated() {
        val result = DocumentPickHelper.preparePicked(emptyList())
        assertTrue(result.picked.isEmpty())
        assertEquals(0, result.totalFound)
        assertFalse(result.isTruncated)
    }
}
