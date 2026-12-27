import ActivityKit
@available(iOS 16.1, *)
struct GoalStatus:ActivityAttributes {
    struct ContentState:Codable,Hashable { var percent:Int }
    let index:Int
}
