import Foundation
import UIKit
import Capacitor

@objc(EdgeToEdgePlugin)
public class EdgeToEdgePlugin: CAPPlugin, CAPBridgedPlugin {
    private let pluginVersion: String = "9.0.0"
    public let identifier = "EdgeToEdgePlugin"
    public let jsName = "EdgeToEdge"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "enable", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "disable", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "getInsets", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "setBackgroundColor", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "setStatusBarStyle", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "setNavigationBarStyle", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "getPluginVersion", returnType: CAPPluginReturnPromise)
    ]

    private var implementation: EdgeToEdge?

    override public func load() {
        let pluginConfig = getConfig()
        let configuredColor: UIColor?
        if let hex = pluginConfig.getString("backgroundColor"), !hex.isEmpty {
            configuredColor = EdgeToEdge.parseHexColor(hex)
        } else {
            configuredColor = nil
        }

        let injectCssVariables = pluginConfig.getBoolean("injectCssVariables", true)
        let configuration = EdgeToEdgeConfiguration(
            backgroundColor: configuredColor,
            injectCssVariables: injectCssVariables
        )

        let edgeToEdge = EdgeToEdge(bridge: bridge, configuration: configuration) { [weak self] insets in
            self?.notifyListeners("insetsChanged", data: insets.toDictionary(), retainUntilConsumed: true)
        }
        implementation = edgeToEdge
        edgeToEdge.install()
    }

    deinit {
        implementation?.cleanup()
    }

    @objc func enable(_ call: CAPPluginCall) {
        guard let implementation = implementation else {
            call.resolve()
            return
        }
        implementation.enable {
            call.resolve()
        }
    }

    @objc func disable(_ call: CAPPluginCall) {
        guard let implementation = implementation else {
            call.resolve()
            return
        }
        implementation.disable {
            call.resolve()
        }
    }

    @objc func getInsets(_ call: CAPPluginCall) {
        guard let implementation = implementation else {
            call.resolve(SafeAreaInsetsData().toDictionary())
            return
        }
        implementation.getInsets { insets in
            call.resolve(insets.toDictionary())
        }
    }

    @objc func setBackgroundColor(_ call: CAPPluginCall) {
        guard let colorHex = call.getString("color"), !colorHex.isEmpty else {
            call.reject("Missing required \"color\" option.")
            return
        }
        guard let parsedColor = EdgeToEdge.parseHexColor(colorHex) else {
            call.reject("Invalid hex color \"\(colorHex)\". Expected #RRGGBB or #AARRGGBB.")
            return
        }
        guard let implementation = implementation else {
            call.resolve()
            return
        }
        implementation.setBackgroundColor(parsedColor) {
            call.resolve()
        }
    }

    @objc func setStatusBarStyle(_ call: CAPPluginCall) {
        guard let style = call.getString("style"), !style.isEmpty else {
            call.reject("Missing required \"style\" option.")
            return
        }
        guard let normalized = EdgeToEdge.validateBarStyle(style) else {
            call.reject("Invalid bar style \"\(style)\". Expected \"light\" or \"dark\".")
            return
        }
        guard let implementation = implementation else {
            call.resolve()
            return
        }
        implementation.setStatusBarStyle(normalized) {
            call.resolve()
        }
    }

    @objc func setNavigationBarStyle(_ call: CAPPluginCall) {
        guard let style = call.getString("style"), !style.isEmpty else {
            call.reject("Missing required \"style\" option.")
            return
        }
        guard EdgeToEdge.validateBarStyle(style) != nil else {
            call.reject("Invalid bar style \"\(style)\". Expected \"light\" or \"dark\".")
            return
        }
        // iOS does not expose an Android-style system navigation bar; resolve cleanly.
        call.resolve()
    }

    @objc func getPluginVersion(_ call: CAPPluginCall) {
        call.resolve([
            "version": pluginVersion
        ])
    }
}
