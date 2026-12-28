import Foundation

/// Offline cosmetic game state. No ledger, provider, real balance, or payment APIs.
struct WorldState: Equatable {
    static let maxValue = 999_999
    static let requiredXP = [0, 40, 100, 180]
    static let reward = [35, 60, 85, 110]
    static let price = [0, 80, 160, 260]
    private(set) var credits = 0
    private(set) var xp = 0
    private(set) var day = -1
    private(set) var daily = 0
    private(set) var jobs = 0
    private(set) var owned = 1
    private(set) var equipped = 0

    init(_ serialized: String = "") {
        let fields = serialized.split(separator: ",", omittingEmptySubsequences: false)
        guard fields.count == 8, fields[0] == "BW1" else { return }
        let values = fields.dropFirst().compactMap { Int($0) }
        guard values.count == 7 else { return }
        let c = values[0], x = values[1], d = values[2], a = values[3]
        let j = values[4], o = values[5], e = values[6]
        guard (0...Self.maxValue).contains(c), (0...Self.maxValue).contains(x),
              (-1...Int(Int32.max)).contains(d), (0...1).contains(a), (0...15).contains(j),
              (1...15).contains(o), o & 1 == 1, (0...3).contains(e), o & (1 << e) != 0,
              d != -1 || (a == 0 && j == 0) else { return }
        credits = c; xp = x; day = d; daily = a; jobs = j; owned = o; equipped = e
    }

    var encoded: String { "BW1,\(credits),\(xp),\(day),\(daily),\(jobs),\(owned),\(equipped)" }
    static var today: Int { Int(Date().timeIntervalSince1970 / 86_400) }
    var level: Int { 1 + xp / 40 }
    mutating func rollover(_ utcDay: Int) {
        if utcDay >= 0 && utcDay <= Int(Int32.max) && utcDay > day {
            day = utcDay; daily = 0; jobs = 0
        }
    }
    func unlocked(_ index: Int) -> Bool {
        Self.requiredXP.indices.contains(index) && xp >= Self.requiredXP[index]
    }
    func completed(_ index: Int) -> Bool {
        (0...3).contains(index) && jobs & (1 << index) != 0
    }
    func owns(_ index: Int) -> Bool {
        (0...3).contains(index) && owned & (1 << index) != 0
    }
    private mutating func earn(_ value: Int, _ points: Int) {
        credits = min(Self.maxValue, credits + value); xp = min(Self.maxValue, xp + points)
    }
    mutating func claim(_ utcDay: Int) -> Bool {
        rollover(utcDay)
        guard utcDay >= 0, utcDay == day, daily == 0 else { return false }
        daily = 1; earn(50, 10); return true
    }
    mutating func job(_ index: Int, _ utcDay: Int) -> Bool {
        rollover(utcDay)
        guard utcDay >= 0, utcDay == day, unlocked(index), !completed(index) else { return false }
        jobs |= 1 << index; earn(Self.reward[index], 20); return true
    }
    mutating func equipOrBuy(_ index: Int) -> Bool {
        guard Self.price.indices.contains(index) else { return false }
        if !owns(index) {
            guard credits >= Self.price[index] else { return false }
            credits -= Self.price[index]; owned |= 1 << index
        }
        equipped = index; return true
    }
}
