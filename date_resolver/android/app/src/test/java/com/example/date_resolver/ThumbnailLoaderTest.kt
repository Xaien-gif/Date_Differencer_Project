package com.example.date_resolver

import org.junit.Assert.assertEquals
import org.junit.Test

/** V3.2 pure sampling math: both edges must land near/below 180px before
 *  the loader's hard ensureWithinTarget cap. No Android types touched. */
class ThumbnailLoaderTest {

    @Test
    fun largePhotoSamplesDownAggressively() {
        assertEquals(16, ThumbnailLoader.calculateInSampleSize(4000, 3000))
        assertEquals(16, ThumbnailLoader.calculateInSampleSize(3000, 4000))
    }

    @Test
    fun alreadySmallImagesAreNotSampled() {
        assertEquals(1, ThumbnailLoader.calculateInSampleSize(100, 100))
        assertEquals(1, ThumbnailLoader.calculateInSampleSize(50, 80))
        assertEquals(1, ThumbnailLoader.calculateInSampleSize(199, 199))
    }

    @Test
    fun justOverTargetDoublesOnce() {
        assertEquals(2, ThumbnailLoader.calculateInSampleSize(400, 50))
        assertEquals(2, ThumbnailLoader.calculateInSampleSize(360, 360))
    }

    @Test
    fun panoramaSamplesByLongEdge() {
        assertEquals(32, ThumbnailLoader.calculateInSampleSize(8000, 100))
        assertEquals(32, ThumbnailLoader.calculateInSampleSize(100, 8000))
    }

    @Test
    fun invalidInputsFallBackToOne() {
        assertEquals(1, ThumbnailLoader.calculateInSampleSize(0, 100))
        assertEquals(1, ThumbnailLoader.calculateInSampleSize(100, 0))
        assertEquals(1, ThumbnailLoader.calculateInSampleSize(-4000, 3000))
        assertEquals(1, ThumbnailLoader.calculateInSampleSize(4000, 3000, maxDim = 0))
    }

    @Test
    fun customMaxDimIsHonoured() {
        assertEquals(8, ThumbnailLoader.calculateInSampleSize(4000, 3000, maxDim = 500))
    }
}
