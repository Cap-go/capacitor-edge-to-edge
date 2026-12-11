import Foundation
import UIKit

public struct SafeAreaInsetsData: Equatable {
    public let top: Double
    public let right: Double
    public let bottom: Double
    public let left: Double

    public init(top: Double = 0, right: Double = 0, bottom: Double = 0, left: Double = 0) {
        self.top = top
        self.right = right
        self.bottom = bottom
        self.left = left
    }

    public init(edgeInsets: UIEdgeInsets) {
        self.top = EdgeToEdge.roundInset(edgeInsets.top)
        self.right = EdgeToEdge.roundInset(edgeInsets.right)
        self.bottom = EdgeToEdge.roundInset(edgeInsets.bottom)
        self.left = EdgeToEdge.roundInset(edgeInsets.left)
    }

    public func toDictionary() -> [String: Double] {
        return [
            "top": top,
            "right": right,
            "bottom": bottom,
            "left": left
        ]
    }
}

public struct EdgeToEdgeConfiguration {
    public let backgroundColor: UIColor?
    public let injectCssVariables: Bool

    public init(backgroundColor: UIColor? = nil, injectCssVariables: Bool = true) {
        self.backgroundColor = backgroundColor
        self.injectCssVariables = injectCssVariables
    }
}
