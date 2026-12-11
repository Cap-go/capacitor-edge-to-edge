package app.capgo.edge_to_edge

import com.getcapacitor.JSObject
import com.getcapacitor.Logger
import com.getcapacitor.Plugin
import com.getcapacitor.PluginCall
import com.getcapacitor.PluginMethod
import com.getcapacitor.annotation.CapacitorPlugin

@CapacitorPlugin(name = "EdgeToEdge")
class EdgeToEdgePlugin : Plugin() {
    private val pluginVersion = "9.0.0"
    private lateinit var implementation: EdgeToEdge

    override fun load() {
        val pluginConfig = getConfig()
        val backgroundColorHex = pluginConfig.getString("backgroundColor")
        val parsedColor = if (!backgroundColorHex.isNullOrBlank()) {
            try {
                EdgeToEdgeUtils.parseHexColor(backgroundColorHex)
            } catch (error: IllegalArgumentException) {
                Logger.warn("EdgeToEdge", "Ignoring invalid configured backgroundColor: ${error.message}")
                null
            }
        } else {
            null
        }

        val edgeToEdgeConfig = EdgeToEdgeConfig(
            backgroundColor = parsedColor,
            injectCssVariables = pluginConfig.getBoolean("injectCssVariables", true),
            applyMargins = pluginConfig.getBoolean("applyMargins", true),
        )

        implementation = EdgeToEdge(bridge, edgeToEdgeConfig) { insets ->
            notifyListeners(EVENT_INSETS_CHANGED, insets.toJSObject(), true)
        }
        implementation.install()
    }

    override fun handleOnResume() {
        super.handleOnResume()
        if (::implementation.isInitialized) {
            implementation.refreshOnResume()
        }
    }

    override fun handleOnDestroy() {
        if (::implementation.isInitialized) {
            implementation.destroy()
        }
        super.handleOnDestroy()
    }

    @PluginMethod
    fun enable(call: PluginCall) {
        implementation.enable {
            call.resolve()
        }
    }

    @PluginMethod
    fun disable(call: PluginCall) {
        implementation.disable {
            call.resolve()
        }
    }

    @PluginMethod
    fun getInsets(call: PluginCall) {
        implementation.getInsets { insets ->
            call.resolve(insets.toJSObject())
        }
    }

    @PluginMethod
    fun setBackgroundColor(call: PluginCall) {
        val color = call.getString("color")
        if (color.isNullOrBlank()) {
            call.reject("Missing required \"color\" option.")
            return
        }
        try {
            implementation.setBackgroundColor(color) {
                call.resolve()
            }
        } catch (error: IllegalArgumentException) {
            call.reject(error.message ?: "Invalid color value.")
        }
    }

    @PluginMethod
    fun setStatusBarStyle(call: PluginCall) {
        val style = call.getString("style")
        if (style.isNullOrBlank()) {
            call.reject("Missing required \"style\" option.")
            return
        }
        try {
            implementation.setStatusBarStyle(style) {
                call.resolve()
            }
        } catch (error: IllegalArgumentException) {
            call.reject(error.message ?: "Invalid style value.")
        }
    }

    @PluginMethod
    fun setNavigationBarStyle(call: PluginCall) {
        val style = call.getString("style")
        if (style.isNullOrBlank()) {
            call.reject("Missing required \"style\" option.")
            return
        }
        try {
            implementation.setNavigationBarStyle(style) {
                call.resolve()
            }
        } catch (error: IllegalArgumentException) {
            call.reject(error.message ?: "Invalid style value.")
        }
    }

    @PluginMethod
    fun getPluginVersion(call: PluginCall) {
        val ret = JSObject().apply {
            put("version", pluginVersion)
        }
        call.resolve(ret)
    }

    companion object {
        private const val EVENT_INSETS_CHANGED = "insetsChanged"
    }
}
