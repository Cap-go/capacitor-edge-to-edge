import Foundation
import UIKit
import WebKit
import Capacitor

private final class SafeAreaObserverView: UIView {
    var onInsetsUpdated: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        isOpaque = false
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        onInsetsUpdated?()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        onInsetsUpdated?()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        onInsetsUpdated?()
    }
}

public final class EdgeToEdge {
    private weak var bridge: CAPBridgeProtocol?
    private let configuration: EdgeToEdgeConfiguration
    private let onInsetsChanged: (SafeAreaInsetsData) -> Void

    private var isEnabled: Bool = true
    private var backgroundColor: UIColor?
    private var currentInsets: SafeAreaInsetsData = SafeAreaInsetsData()
    private var lastNotifiedInsets: SafeAreaInsetsData?

    private var hasStoredOriginalState: Bool = false
    private var originalWindowBackgroundColor: UIColor?
    private var originalViewBackgroundColor: UIColor?
    private var originalWebViewBackgroundColor: UIColor?
    private var originalScrollViewBackgroundColor: UIColor?
    private var originalContentInsetAdjustmentBehavior: UIScrollView.ContentInsetAdjustmentBehavior?

    private weak var observerView: SafeAreaObserverView?
    private var notificationTokens: [NSObjectProtocol] = []

    public init(
        bridge: CAPBridgeProtocol? = nil,
        configuration: EdgeToEdgeConfiguration = EdgeToEdgeConfiguration(),
        onInsetsChanged: @escaping (SafeAreaInsetsData) -> Void = { _ in }
    ) {
        self.bridge = bridge
        self.configuration = configuration
        self.backgroundColor = configuration.backgroundColor
        self.onInsetsChanged = onInsetsChanged
    }

    deinit {
        for token in notificationTokens {
            NotificationCenter.default.removeObserver(token)
        }
        notificationTokens.removeAll()
    }

    public func install() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.installObserverView()
            self.installNotificationObservers()
            self.captureOriginalStateIfNeeded()
            self.applyEdgeToEdgeState()
            self.refreshInsets(notifyIfChanged: true)
        }
    }

    public func enable(completion: @escaping () -> Void) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                completion()
                return
            }
            self.isEnabled = true
            self.installObserverView()
            self.captureOriginalStateIfNeeded()
            self.applyEdgeToEdgeState()
            self.refreshInsets(notifyIfChanged: true)
            completion()
        }
    }

    public func disable(completion: @escaping () -> Void) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                completion()
                return
            }
            self.isEnabled = false
            self.restoreOriginalState()
            self.clearCssVariables()
            completion()
        }
    }

    public func getInsets(completion: @escaping (SafeAreaInsetsData) -> Void) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                completion(SafeAreaInsetsData())
                return
            }
            let insets = self.readSafeAreaInsets()
            self.currentInsets = insets
            if self.isEnabled && self.configuration.injectCssVariables {
                self.injectCssVariables(insets)
            }
            completion(insets)
        }
    }

    public func setBackgroundColor(_ color: UIColor, completion: @escaping () -> Void) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                completion()
                return
            }
            self.backgroundColor = color
            if self.isEnabled {
                self.captureOriginalStateIfNeeded()
                self.applyBackgroundColor(color)
            }
            completion()
        }
    }

    public func setStatusBarStyle(_ style: String, completion: @escaping () -> Void) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                completion()
                return
            }
            let uiStyle: UIStatusBarStyle = style == "light" ? .lightContent : .darkContent
            self.bridge?.statusBarStyle = uiStyle
            self.bridge?.viewController?.setNeedsStatusBarAppearanceUpdate()
            completion()
        }
    }

    public func cleanup() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            for token in self.notificationTokens {
                NotificationCenter.default.removeObserver(token)
            }
            self.notificationTokens.removeAll()
            self.observerView?.removeFromSuperview()
            self.observerView = nil
        }
    }
}

public extension EdgeToEdge {
    static func roundInset(_ value: CGFloat) -> Double {
        let numeric = Double(value)
        if !numeric.isFinite || numeric <= 0 {
            return 0
        }
        return (numeric * 100.0).rounded() / 100.0
    }

    static func parseHexColor(_ color: String) -> UIColor? {
        let trimmed = color.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("#") else {
            return nil
        }

        let hex = String(trimmed.dropFirst())
        guard hex.count == 6 || hex.count == 8 else {
            return nil
        }

        guard let value = UInt64(hex, radix: 16) else {
            return nil
        }

        let alpha: CGFloat
        let red: CGFloat
        let green: CGFloat
        let blue: CGFloat

        if hex.count == 6 {
            alpha = 1.0
            red = CGFloat((value & 0xFF0000) >> 16) / 255.0
            green = CGFloat((value & 0x00FF00) >> 8) / 255.0
            blue = CGFloat(value & 0x0000FF) / 255.0
        } else {
            alpha = CGFloat((value & 0xFF000000) >> 24) / 255.0
            red = CGFloat((value & 0x00FF0000) >> 16) / 255.0
            green = CGFloat((value & 0x0000FF00) >> 8) / 255.0
            blue = CGFloat(value & 0x000000FF) / 255.0
        }

        return UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }

    static func validateBarStyle(_ style: String) -> String? {
        let normalized = style.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized == "light" || normalized == "dark" {
            return normalized
        }
        return nil
    }
}

private extension EdgeToEdge {
    func installObserverView() {
        guard observerView == nil, let hostView = bridge?.viewController?.view else {
            return
        }
        let view = SafeAreaObserverView(frame: hostView.bounds)
        view.onInsetsUpdated = { [weak self] in
            self?.refreshInsets(notifyIfChanged: true)
        }
        hostView.addSubview(view)
        observerView = view
    }

    func installNotificationObservers() {
        guard notificationTokens.isEmpty else {
            return
        }

        let center = NotificationCenter.default
        let orientationToken = center.addObserver(
            forName: UIDevice.orientationDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.refreshInsets(notifyIfChanged: true)
        }
        let activeToken = center.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.refreshInsets(notifyIfChanged: true)
        }

        notificationTokens = [orientationToken, activeToken]
    }

    func captureOriginalStateIfNeeded() {
        guard !hasStoredOriginalState else {
            return
        }
        originalWindowBackgroundColor = activeWindow()?.backgroundColor
        originalViewBackgroundColor = bridge?.viewController?.view.backgroundColor
        originalWebViewBackgroundColor = bridge?.webView?.backgroundColor
        originalScrollViewBackgroundColor = bridge?.webView?.scrollView.backgroundColor
        originalContentInsetAdjustmentBehavior = bridge?.webView?.scrollView.contentInsetAdjustmentBehavior
        hasStoredOriginalState = true
    }

    func applyEdgeToEdgeState() {
        bridge?.webView?.scrollView.contentInsetAdjustmentBehavior = .never
        if let color = backgroundColor {
            applyBackgroundColor(color)
        }
    }

    func applyBackgroundColor(_ color: UIColor) {
        activeWindow()?.backgroundColor = color
        bridge?.viewController?.view.backgroundColor = color
        bridge?.webView?.backgroundColor = color
        bridge?.webView?.scrollView.backgroundColor = color
    }

    func restoreOriginalState() {
        guard hasStoredOriginalState else {
            return
        }
        if let behavior = originalContentInsetAdjustmentBehavior {
            bridge?.webView?.scrollView.contentInsetAdjustmentBehavior = behavior
        }
        activeWindow()?.backgroundColor = originalWindowBackgroundColor
        bridge?.viewController?.view.backgroundColor = originalViewBackgroundColor
        bridge?.webView?.backgroundColor = originalWebViewBackgroundColor
        bridge?.webView?.scrollView.backgroundColor = originalScrollViewBackgroundColor
        hasStoredOriginalState = false
    }

    func refreshInsets(notifyIfChanged: Bool) {
        let insets = readSafeAreaInsets()
        currentInsets = insets

        if isEnabled && configuration.injectCssVariables {
            injectCssVariables(insets)
        }

        if notifyIfChanged && lastNotifiedInsets != insets {
            lastNotifiedInsets = insets
            onInsetsChanged(insets)
        }
    }

    func readSafeAreaInsets() -> SafeAreaInsetsData {
        if let window = activeWindow() {
            return SafeAreaInsetsData(edgeInsets: window.safeAreaInsets)
        }
        if let rootView = bridge?.viewController?.view {
            return SafeAreaInsetsData(edgeInsets: rootView.safeAreaInsets)
        }
        return SafeAreaInsetsData()
    }

    func activeWindow() -> UIWindow? {
        if let vcWindow = bridge?.viewController?.view.window {
            return vcWindow
        }
        let scenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
        let activeScene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        return activeScene?.windows.first { $0.isKeyWindow } ?? activeScene?.windows.first
    }

    func injectCssVariables(_ insets: SafeAreaInsetsData) {
        guard let webView = bridge?.webView else {
            return
        }
        let script = """
            (function(){var r=document.documentElement;if(!r)return;\
            r.style.setProperty('--safe-area-inset-top','\(insets.top)px');\
            r.style.setProperty('--safe-area-inset-right','\(insets.right)px');\
            r.style.setProperty('--safe-area-inset-bottom','\(insets.bottom)px');\
            r.style.setProperty('--safe-area-inset-left','\(insets.left)px');\
            })();
            """
        webView.evaluateJavaScript(script, completionHandler: nil)
    }

    func clearCssVariables() {
        guard let webView = bridge?.webView else {
            return
        }
        let script = """
            (function(){var r=document.documentElement;if(!r)return;\
            r.style.removeProperty('--safe-area-inset-top');\
            r.style.removeProperty('--safe-area-inset-right');\
            r.style.removeProperty('--safe-area-inset-bottom');\
            r.style.removeProperty('--safe-area-inset-left');\
            })();
            """
        webView.evaluateJavaScript(script, completionHandler: nil)
    }
}
