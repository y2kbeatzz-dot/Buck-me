import Foundation

/// Point-based gesture policy, independent of SwiftUI and persistence.
enum BMDesignInteraction {
    static func swipeDelta(x: Double, y: Double, predictedX: Double) -> Int {
        guard abs(x) > abs(y) * 1.25 else { return 0 }
        let longDrag = abs(x) >= 85
        let flick = abs(x) >= 24 && abs(predictedX) >= 120 && x * predictedX > 0
        return longDrag || flick ? (x < 0 ? 1 : -1) : 0
    }

    static func bounded(_ index: Int, delta: Int, count: Int) -> Int {
        min(max(0, count-1), max(0, index+delta))
    }

    static func wrapped(_ index: Int, delta: Int, count: Int) -> Int {
        guard count > 0 else { return 0 }
        return ((index + delta) % count + count) % count
    }
}
