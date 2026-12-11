package app.capgo.edge_to_edge

import android.graphics.drawable.Drawable
import android.view.ViewGroup
import android.webkit.WebView
import androidx.core.view.ViewCompat
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import com.getcapacitor.Bridge
import com.getcapacitor.WebViewListener

class EdgeToEdge(
    private val bridge: Bridge,
    private val config: EdgeToEdgeConfig,
    private val onInsetsChanged: (SafeAreaInsets) -> Unit,
) {
    @Volatile
    private var isEnabled: Boolean = true

    @Volatile
    private var backgroundColor: Int? = config.backgroundColor

    @Volatile
    private var currentInsets: SafeAreaInsets = SafeAreaInsets()

    @Volatile
    private var lastNotifiedInsets: SafeAreaInsets? = null

    private var originalParentBackground: Drawable? = null
    private var hasStoredOriginalBackground: Boolean = false
    private var hasAppliedMargins: Boolean = false
    private var webViewListener: WebViewListener? = null

    fun install() {
        val listener = object : WebViewListener() {
            override fun onPageLoaded(webView: WebView) {
                if (isEnabled && config.injectCssVariables) {
                    injectCssVariables(webView, currentInsets)
                }
            }
        }
        webViewListener = listener
        bridge.addWebViewListener(listener)

        runOnMainThread {
            val activity = bridge.activity ?: return@runOnMainThread
            val webView = bridge.webView ?: return@runOnMainThread

            WindowCompat.setDecorFitsSystemWindows(activity.window, false)
            applyBackgroundColorToParent(webView)
            attachInsetsListener(webView)
            ViewCompat.requestApplyInsets(webView)
        }
    }

    fun enable(onComplete: () -> Unit) {
        isEnabled = true
        runOnMainThread {
            val activity = bridge.activity
            val webView = bridge.webView
            if (activity != null) {
                WindowCompat.setDecorFitsSystemWindows(activity.window, false)
            }
            if (webView != null) {
                applyBackgroundColorToParent(webView)
                attachInsetsListener(webView)
                val rootInsets = ViewCompat.getRootWindowInsets(webView)
                if (rootInsets != null) {
                    handleWindowInsets(webView, rootInsets)
                } else if (config.injectCssVariables) {
                    injectCssVariables(webView, currentInsets)
                }
                ViewCompat.requestApplyInsets(webView)
            }
            onComplete()
        }
    }

    fun disable(onComplete: () -> Unit) {
        isEnabled = false
        runOnMainThread {
            val webView = bridge.webView
            if (webView != null) {
                resetMargins(webView)
                restoreParentBackground(webView)
                clearCssVariables(webView)
                ViewCompat.requestApplyInsets(webView)
            }
            onComplete()
        }
    }

    fun getInsets(onResult: (SafeAreaInsets) -> Unit) {
        runOnMainThread {
            val webView = bridge.webView
            if (webView != null) {
                val rootInsets = ViewCompat.getRootWindowInsets(webView)
                if (rootInsets != null) {
                    val computed = computeInsets(rootInsets)
                    currentInsets = computed
                    if (isEnabled && config.injectCssVariables) {
                        injectCssVariables(webView, computed)
                    }
                }
            }
            onResult(currentInsets)
        }
    }

    fun setBackgroundColor(colorHex: String, onComplete: () -> Unit) {
        val parsedColor = EdgeToEdgeUtils.parseHexColor(colorHex)
        backgroundColor = parsedColor
        runOnMainThread {
            val webView = bridge.webView
            if (isEnabled && webView != null) {
                applyBackgroundColorToParent(webView)
            }
            onComplete()
        }
    }

    fun setStatusBarStyle(style: String, onComplete: () -> Unit) {
        val normalized = EdgeToEdgeUtils.validateBarStyle(style)
        val useDarkIcons = normalized == "dark"
        runOnMainThread {
            val window = bridge.activity?.window
            if (window != null) {
                val controller = WindowCompat.getInsetsController(window, window.decorView)
                controller.isAppearanceLightStatusBars = useDarkIcons
            }
            onComplete()
        }
    }

    fun setNavigationBarStyle(style: String, onComplete: () -> Unit) {
        val normalized = EdgeToEdgeUtils.validateBarStyle(style)
        val useDarkIcons = normalized == "dark"
        runOnMainThread {
            val window = bridge.activity?.window
            if (window != null) {
                val controller = WindowCompat.getInsetsController(window, window.decorView)
                controller.isAppearanceLightNavigationBars = useDarkIcons
            }
            onComplete()
        }
    }

    fun refreshOnResume() {
        if (!isEnabled) {
            return
        }
        runOnMainThread {
            val webView = bridge.webView ?: return@runOnMainThread
            ViewCompat.requestApplyInsets(webView)
            if (config.injectCssVariables) {
                injectCssVariables(webView, currentInsets)
            }
        }
    }

    fun destroy() {
        val listener = webViewListener
        if (listener != null) {
            bridge.removeWebViewListener(listener)
            webViewListener = null
        }
        runOnMainThread {
            val webView = bridge.webView
            if (webView != null) {
                ViewCompat.setOnApplyWindowInsetsListener(webView, null)
            }
        }
    }

    private fun attachInsetsListener(webView: WebView) {
        ViewCompat.setOnApplyWindowInsetsListener(webView) { view, windowInsets ->
            handleWindowInsets(view as? WebView ?: webView, windowInsets)
        }
    }

    private fun handleWindowInsets(webView: WebView, windowInsets: WindowInsetsCompat): WindowInsetsCompat {
        val insetTypes = WindowInsetsCompat.Type.systemBars() or
            WindowInsetsCompat.Type.displayCutout() or
            WindowInsetsCompat.Type.ime()
        val rawInsets = windowInsets.getInsets(insetTypes)
        val density = bridge.activity?.resources?.displayMetrics?.density ?: 1f

        val computed = SafeAreaInsets(
            top = EdgeToEdgeUtils.pxToDp(rawInsets.top, density),
            right = EdgeToEdgeUtils.pxToDp(rawInsets.right, density),
            bottom = EdgeToEdgeUtils.pxToDp(rawInsets.bottom, density),
            left = EdgeToEdgeUtils.pxToDp(rawInsets.left, density),
        )
        currentInsets = computed

        if (isEnabled && config.applyMargins) {
            applyMargins(webView, rawInsets.left, rawInsets.top, rawInsets.right, rawInsets.bottom)
            applyBackgroundColorToParent(webView)
        }

        if (isEnabled && config.injectCssVariables) {
            injectCssVariables(webView, computed)
        }

        if (lastNotifiedInsets != computed) {
            lastNotifiedInsets = computed
            onInsetsChanged(computed)
        }

        return if (isEnabled && config.applyMargins) {
            WindowInsetsCompat.CONSUMED
        } else {
            windowInsets
        }
    }

    private fun computeInsets(windowInsets: WindowInsetsCompat): SafeAreaInsets {
        val insetTypes = WindowInsetsCompat.Type.systemBars() or
            WindowInsetsCompat.Type.displayCutout() or
            WindowInsetsCompat.Type.ime()
        val rawInsets = windowInsets.getInsets(insetTypes)
        val density = bridge.activity?.resources?.displayMetrics?.density ?: 1f
        return SafeAreaInsets(
            top = EdgeToEdgeUtils.pxToDp(rawInsets.top, density),
            right = EdgeToEdgeUtils.pxToDp(rawInsets.right, density),
            bottom = EdgeToEdgeUtils.pxToDp(rawInsets.bottom, density),
            left = EdgeToEdgeUtils.pxToDp(rawInsets.left, density),
        )
    }

    private fun applyMargins(webView: WebView, left: Int, top: Int, right: Int, bottom: Int) {
        val layoutParams = webView.layoutParams as? ViewGroup.MarginLayoutParams ?: return
        if (
            layoutParams.leftMargin != left ||
            layoutParams.topMargin != top ||
            layoutParams.rightMargin != right ||
            layoutParams.bottomMargin != bottom
        ) {
            layoutParams.setMargins(left, top, right, bottom)
            webView.layoutParams = layoutParams
        }
        hasAppliedMargins = true
    }

    private fun resetMargins(webView: WebView) {
        if (!hasAppliedMargins) {
            return
        }
        val layoutParams = webView.layoutParams as? ViewGroup.MarginLayoutParams ?: return
        layoutParams.setMargins(0, 0, 0, 0)
        webView.layoutParams = layoutParams
        hasAppliedMargins = false
    }

    private fun applyBackgroundColorToParent(webView: WebView) {
        val color = backgroundColor ?: return
        val parent = webView.parent as? ViewGroup ?: return
        if (!hasStoredOriginalBackground) {
            originalParentBackground = parent.background
            hasStoredOriginalBackground = true
        }
        parent.setBackgroundColor(color)
    }

    private fun restoreParentBackground(webView: WebView) {
        if (!hasStoredOriginalBackground) {
            return
        }
        val parent = webView.parent as? ViewGroup ?: return
        parent.background = originalParentBackground
        originalParentBackground = null
        hasStoredOriginalBackground = false
    }

    private fun injectCssVariables(webView: WebView, insets: SafeAreaInsets) {
        val script =
            "(function(){var r=document.documentElement;if(!r)return;" +
                "r.style.setProperty('--safe-area-inset-top','${insets.top}px');" +
                "r.style.setProperty('--safe-area-inset-right','${insets.right}px');" +
                "r.style.setProperty('--safe-area-inset-bottom','${insets.bottom}px');" +
                "r.style.setProperty('--safe-area-inset-left','${insets.left}px');" +
                "})();"
        webView.evaluateJavascript(script, null)
    }

    private fun clearCssVariables(webView: WebView) {
        val script =
            "(function(){var r=document.documentElement;if(!r)return;" +
                "r.style.removeProperty('--safe-area-inset-top');" +
                "r.style.removeProperty('--safe-area-inset-right');" +
                "r.style.removeProperty('--safe-area-inset-bottom');" +
                "r.style.removeProperty('--safe-area-inset-left');" +
                "})();"
        webView.evaluateJavascript(script, null)
    }

    private fun runOnMainThread(block: () -> Unit) {
        bridge.executeOnMainThread(block)
    }
}
