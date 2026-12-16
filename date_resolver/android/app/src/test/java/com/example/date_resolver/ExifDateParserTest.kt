package com.example.date_resolver

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import java.util.GregorianCalendar
import java.util.TimeZone

/** V3.1 pure-Java EXIF date parser: offsets, local fallback, validity window. */
class ExifDateParserTest {

    private fun expectedSec(tzId: String, year: Int, month1: Int, day: Int, h: Int, m: Int, s: Int): Long {
        val cal = GregorianCalendar(TimeZone.getTimeZone(tzId))
        cal.set(year, month1 - 1, day, h, m, s)
        cal.set(java.util.Calendar.MILLISECOND, 0)
        return cal.timeInMillis / 1000L
    }

    @Test
    fun validOffsetIsRespected() {
        assertEquals(
            expectedSec("GMT+05:30", 2026, 12, 14, 7, 40, 3),
            ExifDateParser.parseToEpochSec("2026:12:14 07:40:03", "+05:30")
        )
        assertEquals(
            expectedSec("GMT-08:00", 2026, 12, 14, 7, 40, 3),
            ExifDateParser.parseToEpochSec("2026:12:14 07:40:03", "-08:00")
        )
    }

    @Test
    fun missingOrMalformedOffsetFallsBackToLocalZone() {
        val local = expectedSec(TimeZone.getDefault().id, 2026, 12, 14, 7, 40, 3)
        assertEquals(local, ExifDateParser.parseToEpochSec("2026:12:14 07:40:03", null))
        assertEquals(local, ExifDateParser.parseToEpochSec("2026:12:14 07:40:03", "+99:99"))
        assertEquals(local, ExifDateParser.parseToEpochSec("2026:12:14 07:40:03", "garbage"))
    }

    @Test
    fun invalidValuesReturnNull() {
        assertNull(ExifDateParser.parseToEpochSec(null, "+05:30"))
        assertNull(ExifDateParser.parseToEpochSec("", null))
        assertNull(ExifDateParser.parseToEpochSec("0000:00:00 00:00:00", null))
        assertNull(ExifDateParser.parseToEpochSec("1979:12:31 23:59:59", null))
        assertNull(ExifDateParser.parseToEpochSec("2101:01:01 00:00:00", null))
        assertNull(ExifDateParser.parseToEpochSec("2026:13:40 25:00:00", null))
        assertNull(ExifDateParser.parseToEpochSec("2026-12-14 07:40:03", null))
    }

    @Test
    fun gpsDateStampValidation() {
        assertEquals("2026:12:14", ExifDateParser.validGpsDateStamp("2026:12:14"))
        assertNull(ExifDateParser.validGpsDateStamp("2026:02:30"))
        assertNull(ExifDateParser.validGpsDateStamp("1979:12:14"))
        assertNull(ExifDateParser.validGpsDateStamp(null))
    }
}
