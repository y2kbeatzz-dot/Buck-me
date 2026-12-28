import ActivityKit
import Foundation

@available(iOS 16.2, *)
@MainActor
enum WorldLiveActivity {
    static func publish(event: String, level: Int, xp: Int, start: Bool) async throws {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            throw NSError(domain: "BuckWorld", code: 1, userInfo: [NSLocalizedDescriptionKey: "Allow Live Activities in Settings first."])
        }
        let state = WorldActivity.ContentState(event: event, level: level, progress: max(0, min(100, (xp % 40) * 100 / 40)))
        let content = ActivityContent(state: state, staleDate: Date().addingTimeInterval(600))
        let existing = Activity<WorldActivity>.activities.filter { $0.attributes.title == "Buck World" && ($0.activityState == .active || $0.activityState == .stale) }
        if let activity = existing.first {
            await activity.update(content)
            for extra in existing.dropFirst() { await extra.end(nil, dismissalPolicy: .immediate) }
        } else if start {
            _ = try Activity<WorldActivity>.request(attributes: WorldActivity(title: "Buck World"), content: content, pushType: nil)
        }
    }

    static func stop() async {
        for activity in Activity<WorldActivity>.activities where activity.attributes.title == "Buck World" {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}

/// Separate Live Activity for the fictional wallet. No real balance or transaction details.
@available(iOS 16.2, *)
@MainActor
enum SeabrightLive {
    static let key = "world.wallet.live.v1"
    private static let title = "Seabright Wallet"
    private static func snapshot() -> WorldActivity.ContentState {
        let raw = UserDefaults.standard.string(forKey: "world.wallet.native.v1") ?? ""
        let obj = (try? JSONSerialization.jsonObject(with: Data(raw.utf8))) as? [String: Any]
        let vault = max(0, (obj?["vault"] as? Int) ?? 100)
        let story = max(0, min(3, (obj?["story"] as? Int) ?? 0))
        let level = max(story, vault >= 100000 ? 3 : vault >= 10000 ? 2 : vault >= 5000 ? 1 : 0)
        let goals = [5000,10000,100000,500000]
        let progress = Int(min(100, Double(vault) / Double(goals[level]) * 100))
        return WorldActivity.ContentState(event: "Fictional savings goal", level: level + 1, progress: progress)
    }
    static func publish(start: Bool) async throws {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            throw NSError(domain: "SeabrightWallet", code: 1, userInfo: [NSLocalizedDescriptionKey: "Enable Live Activities in Settings first."])
        }
        let state = snapshot()
        let content = ActivityContent(state: state, staleDate: Date().addingTimeInterval(600))
        let existing = Activity<WorldActivity>.activities.filter { $0.attributes.title == title && ($0.activityState == .active || $0.activityState == .stale) }
        if let activity = existing.first {
            if start || activity.content.state != state { await activity.update(content) }
            for extra in existing.dropFirst() { await extra.end(nil, dismissalPolicy: .immediate) }
        } else if start {
            _ = try Activity<WorldActivity>.request(attributes: WorldActivity(title: title), content: content, pushType: nil)
        }
    }
    static func stop() async {
        for activity in Activity<WorldActivity>.activities where activity.attributes.title == title {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}
