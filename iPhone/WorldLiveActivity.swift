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
        let existing = Activity<WorldActivity>.activities.filter { $0.activityState == .active || $0.activityState == .stale }
        if let activity = existing.first {
            await activity.update(content)
            for extra in existing.dropFirst() { await extra.end(nil, dismissalPolicy: .immediate) }
        } else if start {
            _ = try Activity<WorldActivity>.request(attributes: WorldActivity(title: "Buck World"), content: content, pushType: nil)
        }
    }

    static func stop() async {
        for activity in Activity<WorldActivity>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}
