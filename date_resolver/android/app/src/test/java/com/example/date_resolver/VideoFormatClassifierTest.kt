package com.example.date_resolver

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** V2.5 Part 2: pure video container classification (no Android needed). */
class VideoFormatClassifierTest {

    @Test
    fun classifyPriorityHintThenMimeThenExtension() {
        // Sniffed hint (real bytes) beats MIME and extension.
        assertEquals("MOV", VideoFormatClassifier.classify("video/mp4", "a.mp4", "MOV")?.hint)
        // Provider MIME beats the file-name extension.
        assertEquals("WEBM", VideoFormatClassifier.classify("video/webm", "a.mp4", null)?.hint)
        assertEquals("MKV", VideoFormatClassifier.classify("video/x-matroska", "a.mkv", null)?.hint)
        // Extension only when hint and MIME are unknown.
        assertEquals("MP4", VideoFormatClassifier.classify(null, "CLIP.MP4", null)?.hint)
        assertEquals("3GP", VideoFormatClassifier.classify(null, "a.3gp", null)?.hint)
    }

    @Test
    fun mp4ContainerGateMatchesPatcherSupport() {
        assertTrue(VideoFormatClassifier.MP4.isMp4Container)
        assertTrue(VideoFormatClassifier.MOV.isMp4Container)
        assertFalse(VideoFormatClassifier.WEBM.isMp4Container)
        assertFalse(VideoFormatClassifier.MKV.isMp4Container)
        assertFalse(VideoFormatClassifier.THREE_GP.isMp4Container)
        assertEquals("video/quicktime", VideoFormatClassifier.fromMime("video/quicktime")?.mimeType)
        assertEquals("video/x-matroska", VideoFormatClassifier.fromMime("video/mkv")?.mimeType)
    }

    @Test
    fun unknownVideoMimeIsOtherAndImagesAreNull() {
        assertEquals(VideoFormatClassifier.OTHER, VideoFormatClassifier.classify("video/ogg", "a.ogv", null))
        assertNull(VideoFormatClassifier.classify("image/jpeg", "a.jpg", null))
        assertNull(VideoFormatClassifier.classify(null, "a.jpg", null))
    }

    @Test
    fun isVideoMimeAndIsVideoRules() {
        assertTrue(VideoFormatClassifier.isVideoMime("video/mp4"))
        assertTrue(VideoFormatClassifier.isVideoMime(" Video/MP4 "))
        assertFalse(VideoFormatClassifier.isVideoMime("image/jpeg"))
        assertFalse(VideoFormatClassifier.isVideoMime(null))

        assertTrue(VideoFormatClassifier.isVideo("video/mp4", "a.jpg", null))
        assertTrue(VideoFormatClassifier.isVideo(null, "a.mp4", "MP4"))
        assertTrue(VideoFormatClassifier.isVideo(null, "a.mp4", null))
        // A known image MIME wins over a misleading video extension.
        assertFalse(VideoFormatClassifier.isVideo("image/jpeg", "a.mp4", null))
        assertFalse(VideoFormatClassifier.isVideo("image/jpeg", "a.jpg", null))
    }

    @Test
    fun extensionOfIsPathAndCaseSafe() {
        assertEquals(".mp4", VideoFormatClassifier.extensionOf("/Movies/CLIP.MP4"))
        assertEquals(".mov", VideoFormatClassifier.extensionOf("a.mov"))
        assertEquals("", VideoFormatClassifier.extensionOf("noext"))
        assertEquals("", VideoFormatClassifier.extensionOf(null))
        assertEquals(VideoKind("MP4", "video/mp4", true), VideoFormatClassifier.fromExtension("MP4"))
    }
}
