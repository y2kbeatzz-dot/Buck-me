import ActivityKit
import Foundation

/// Opt-in, non-financial event for the native Buck World game.
@available(iOS 16.1, *)
struct WorldActivity: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var event: String
        var level: Int
        var progress: Int
    }
    let title: String
}
