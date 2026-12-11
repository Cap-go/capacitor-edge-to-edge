package app.capgo.edge_to_edge

import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test

class EdgeToEdgeUtilsTest {
    @Test
    fun parseHexColor_supportsRgbAndArgb() {
        assertEquals(0xFF0F172A.toInt(), EdgeToEdgeUtils.parseHexColor("#0F172A"))
        assertEquals(0x80FFFFFF.toInt(), EdgeToEdgeUtils.parseHexColor("#80ffffff"))
        assertEquals(0x00000000, EdgeToEdgeUtils.parseHexColor("#00000000"))
    }

    @Test
    fun parseHexColor_rejectsInvalidHex() {
        assertThrows(IllegalArgumentException::class.java) {
            EdgeToEdgeUtils.parseHexColor("0F172A")
        }
        assertThrows(IllegalArgumentException::class.java) {
            EdgeToEdgeUtils.parseHexColor("#FFF")
        }
        assertThrows(IllegalArgumentException::class.java) {
            EdgeToEdgeUtils.parseHexColor("#GGGGGG")
        }
    }

    @Test
    fun validateBarStyle_acceptsLightAndDark() {
        assertEquals("light", EdgeToEdgeUtils.validateBarStyle("light"))
        assertEquals("dark", EdgeToEdgeUtils.validateBarStyle("dark"))
        assertThrows(IllegalArgumentException::class.java) {
            EdgeToEdgeUtils.validateBarStyle("auto")
        }
    }

    @Test
    fun pxToDp_convertsAndRounds() {
        assertEquals(0.0, EdgeToEdgeUtils.pxToDp(0, 3.0f), 0.001)
        assertEquals(0.0, EdgeToEdgeUtils.pxToDp(-10, 3.0f), 0.001)
        assertEquals(24.0, EdgeToEdgeUtils.pxToDp(72, 3.0f), 0.001)
        assertEquals(38.67, EdgeToEdgeUtils.pxToDp(116, 3.0f), 0.001)
        assertEquals(48.0, EdgeToEdgeUtils.pxToDp(48, 0.0f), 0.001)
    }
}
