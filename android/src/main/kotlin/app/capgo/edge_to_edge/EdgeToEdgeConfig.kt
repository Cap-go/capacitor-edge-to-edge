package app.capgo.edge_to_edge

import com.getcapacitor.JSObject
import kotlin.math.round

data class EdgeToEdgeConfig(
    val backgroundColor: Int? = null,
    val injectCssVariables: Boolean = true,
    val applyMargins: Boolean = true,
)

data class SafeAreaInsets(
    val top: Double = 0.0,
    val right: Double = 0.0,
    val bottom: Double = 0.0,
    val left: Double = 0.0,
) {
    fun toJSObject(): JSObject = JSObject().apply {
        put("top", top)
        put("right", right)
        put("bottom", bottom)
        put("left", left)
    }
}

object EdgeToEdgeUtils {
    private val hexColorRegex = Regex("^#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$")

    fun parseHexColor(color: String): Int {
        val trimmed = color.trim()
        if (!hexColorRegex.matches(trimmed)) {
            throw IllegalArgumentException(
                "Invalid hex color \"$color\". Expected #RRGGBB or #AARRGGBB."
            )
        }
        val hex = trimmed.substring(1)
        val parsed = hex.toLong(16)
        return if (hex.length == 6) {
            (0xFF000000L or parsed).toInt()
        } else {
            parsed.toInt()
        }
    }

    fun validateBarStyle(style: String): String {
        val normalized = style.trim()
        if (normalized != "light" && normalized != "dark") {
            throw IllegalArgumentException(
                "Invalid bar style \"$style\". Expected \"light\" or \"dark\"."
            )
        }
        return normalized
    }

    fun pxToDp(px: Int, density: Float): Double {
        if (px <= 0) {
            return 0.0
        }
        val safeDensity = if (density > 0f) density else 1f
        return round((px / safeDensity) * 100.0) / 100.0
    }
}
