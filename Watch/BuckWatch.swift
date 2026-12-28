import SwiftUI
import Foundation
@main struct BuckWatch: App {
    var body:some Scene {WindowGroup{WatchWallet()}}
}
struct WatchWallet:View {
    @AppStorage("handle") var handle = ""
    @State var draft = ""
    @State var error = false
    @State var bill = ""
    @State var count = 2
    @AppStorage("watchSavings") private var saved = 0.0
    @AppStorage("watchPeak") private var peak = 0.0
    @AppStorage("watchGoal") private var goal = 5000.0
    @State private var amount = ""
    @State private var goalDraft = ""
    @State private var savingsError = ""
    @State private var event: BMReaction = .idle
    @State private var eventDate = Date.distantPast
    private var milestones: [Double] { [1.0,20,100,200,400].map { max(0.01,goal) * $0 } }
    private var level: Int { milestones.filter { max(saved,peak) >= $0 }.count }
    private var target: Double { milestones.first { max(saved,peak) < $0 } ?? milestones[4] }
    private func parse(_ input:String) -> Double? {
        let t = input.replacingOccurrences(of:",",with:".")
        guard t.range(of:"^[0-9]{1,8}([.][0-9]{1,2})?$",options:.regularExpression) != nil,let n = Double(t),n > 0 else {return nil}
        return n
    }
    private func react(_ e: BMReaction) { event = e; eventDate = Date() }
    private func change(_ sign: Double) {
        guard let n = parse(amount), saved + sign*n >= 0, saved + sign*n <= 99_999_999.99 else { savingsError = "Check amount";return }
        let before = level
        saved = ((saved + sign*n)*100).rounded()/100
        peak = max(peak,saved)
        react(sign > 0 ? (level > before ? .milestone : .deposit) : .withdrawal)
        amount = ""; savingsError = ""
    }
    private var savingsPanel: some View {
        VStack(spacing:5) {
            Text("Family savings").font(.headline)
            BMMascot(level:level,event:event,eventDate:eventDate,animate:true)
                .frame(width:235,height:150).scaleEffect(0.64).frame(height:100).clipped()
            Text(saved,format:.currency(code:"USD")).font(.title3.bold())
            ProgressView(value:min(1,saved/target)).tint(.purple)
            Text(BMMascot.tierName(level)+" · "+String(level)+"/5").font(.caption)
            Text("Next: "+target.formatted(.currency(code:"USD"))).font(.caption2)
            TextField("Amount USD",text:$amount)
            Button("Record deposit"){change(1)}
            Button("Record withdrawal"){change(-1)}
            Button("Record income"){if parse(amount) != nil {react(.income);amount = "";savingsError = ""} else {savingsError = "Check amount"}}
            Button("Record expense"){if parse(amount) != nil {react(.expense);amount = "";savingsError = ""} else {savingsError = "Check amount"}}
            TextField("First goal USD",text:$goalDraft)
            Button("Set first goal"){if let n = parse(goalDraft) {goal = n;goalDraft = "";savingsError = ""} else {savingsError = "Check goal"}}
            if !savingsError.isEmpty {Text(savingsError).font(.caption).foregroundStyle(.red)}
            Text("Local savings tracker; no money moves. Income/expense preview only.").font(.caption2)
        }
    }
    var cents:Int? {
        let input = bill.replacingOccurrences(of:",",with:".")
        guard input.range(of:"^[0-9]{1,7}([.][0-9]{1,2})?$",options:.regularExpression) != nil,let n = Double(input) else{return nil}
        return Int((100*n).rounded())
    }
    var body:some View {
        ScrollView{
            VStack{
                Text("Buck Me").font(.title3.bold().italic()).foregroundStyle(.purple)
                if !handle.isEmpty {Text("$"+handle).bold()}
                savingsPanel
                Divider()
                TextField("Bill in USD",text:$bill)
                Stepper("\(count) people",value:$count,in:2...30)
                if let n = cents {
                    Text(String(format:"$%.2f each",Double(n/count)/100)).bold()
                    if n%count > 0 {Text("\(n%count) add 1¢ each").font(.caption)}
                }
                TextField("Cashtag",text:$draft)
                Button("Save Cashtag"){
                    let t = draft.hasPrefix("$") ? String(draft.dropFirst()) : draft
                    guard t.range(of:"^(?=.*[a-zA-Z])[A-Za-z0-9]{1,20}$",options:.regularExpression) != nil else {error = true;return}
                    handle = t;draft = "";error = false
                }
                if error {Text("Check your tag")}
                if !handle.isEmpty {Button("Remove"){handle = ""}}
            }
        }
    }
}

private enum BMReaction: Equatable {
    case idle, income, expense, deposit, withdrawal, milestone
    var positive: Bool { self == .income || self == .deposit || self == .milestone }
    var negative: Bool { self == .expense || self == .withdrawal }
    var label: String {
        switch self {
        case .idle: return ""
        case .income: return "Income recorded!"
        case .expense: return "Expense recorded"
        case .deposit: return "Savings grew!"
        case .withdrawal: return "Savings updated"
        case .milestone: return "Milestone unlocked!"
        }
    }
}

private struct BMMilestoneRow: View {
    let level: Int
    let accent: Color
    var body: some View {
        HStack(spacing:12) {
            ForEach(0..<5,id:\.self) { i in
                Image(systemName:i < level ? "checkmark.seal.fill" : "lock.circle")
                    .font(.system(size:17,weight:.semibold)).foregroundStyle(i < level ? accent : Color.gray.opacity(0.65))
            }
        }.accessibilityLabel("\(level) of 5 milestones unlocked")
    }
}

// Original animated Nova companion, built from native vector shapes.
private struct BMMascot: View {
    let level: Int
    let event: BMReaction
    let eventDate: Date
    let animate: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    static func tierName(_ level: Int) -> String {
        ["First steps","Sprout","Orbit","Starlight","Supernova","Galaxy"][min(5,max(0,level))]
    }
    var moving: Bool { animate && !reduceMotion }
    var body: some View {
        TimelineView(.periodic(from:.now,by:moving ? 1.0/30.0 : 0.25)) { clock in
            let elapsed = max(0,clock.date.timeIntervalSince(eventDate))
            let t = clock.date.timeIntervalSinceReferenceDate
            let active = event != .idle && elapsed < 2.8
            let current: BMReaction = active ? event : .idle
            let base = moving ? sin(t * 2.4) * 3 : 0
            let jump = moving && current.positive ? -abs(sin(elapsed * 7)) * max(0,1-elapsed/2.8) * 22 : 0
            let wobble = moving && current.negative ? sin(elapsed * 11) * max(0,1-elapsed/2.8) * 7 : 0
            ZStack {
                LinearGradient(colors:[Color(red:0.94,green:0.94,blue:1),level >= 3 ? Color(red:0.88,green:0.96,blue:0.91) : Color(red:0.87,green:0.83,blue:0.98)],startPoint:.topLeading,endPoint:.bottomTrailing)
                sceneDecor
                if current.positive && moving { burst(elapsed:elapsed,celebrate:current == .milestone) }
                Ellipse().fill(Color.indigo.opacity(0.16)).frame(width:95,height:10).offset(y:44)
                creature(current,blink:moving && t.truncatingRemainder(dividingBy:4.7) < 0.14)
                    .offset(x:CGFloat(wobble),y:CGFloat(base+jump))
                    .rotationEffect(.degrees(current.negative ? wobble : 0))
                if active {
                    VStack { Spacer()
                        Text(event.label).font(.caption.bold()).foregroundStyle(Color.indigo)
                            .padding(.horizontal,10).padding(.vertical,4).background(.white.opacity(0.92),in:Capsule())
                    }.padding(.bottom,5)
                }
            }
        }.accessibilityLabel("Savings companion, "+Self.tierName(level))
    }
    var sceneDecor: some View {
        ZStack {
            if level >= 1 {
                ForEach(0..<min(level,5),id:\.self) { i in
                    Image(systemName:i % 2 == 0 ? "sparkle" : "star.fill").font(.system(size:14+CGFloat(i)*2))
                        .foregroundStyle(.purple.opacity(0.55))
                        .offset(x:CGFloat(i % 2 == 0 ? -82-i*3 : 77+i*2),y:CGFloat(-34+i*13))
                }
            }
            if level >= 2 { Capsule().fill(Color.teal.opacity(0.22)).frame(width:145,height:12).rotationEffect(.degrees(-12)).offset(y:39) }
            if level >= 3 {
                ForEach(0..<level,id:\.self){ i in
                    RoundedRectangle(cornerRadius:3).fill(Color.yellow.gradient).frame(width:24,height:8)
                        .offset(x:CGFloat(68 + (i % 2)*24),y:CGFloat(38-i*7))
                }
            }
            if level >= 4 { Image(systemName:"moon.stars.fill").font(.system(size:29)).foregroundStyle(.purple.opacity(0.75)).offset(x:-75,y:-33) }
            if level >= 5 { Image(systemName:"crown.fill").font(.system(size:28)).foregroundStyle(.orange).offset(y:-63) }
        }
    }
    func creature(_ current: BMReaction,blink: Bool) -> some View {
        ZStack {
            HStack(spacing:35) {
                Capsule().fill(Color.indigo.opacity(0.75)).frame(width:18,height:25).rotationEffect(.degrees(-30))
                Capsule().fill(Color.indigo.opacity(0.75)).frame(width:18,height:25).rotationEffect(.degrees(30))
            }.offset(y:37)
            RoundedRectangle(cornerRadius:19).fill(Color.indigo).frame(width:103,height:84).rotationEffect(.degrees(-7)).offset(x:4,y:5)
            RoundedRectangle(cornerRadius:19).fill(LinearGradient(colors:[Color(red:0.75,green:0.65,blue:1),Color(red:0.46,green:0.34,blue:0.89)],startPoint:.topLeading,endPoint:.bottomTrailing))
                .frame(width:103,height:84).rotationEffect(.degrees(-7))
            RoundedRectangle(cornerRadius:16).fill(Color(red:0.97,green:0.95,blue:1)).frame(width:77,height:50).offset(y:2)
            HStack(spacing:20) {
                Capsule().fill(Color.indigo).frame(width:8,height:blink ? 2 : 13)
                Capsule().fill(Color.indigo).frame(width:8,height:blink ? 2 : 13)
            }.offset(y:-5)
            Image(systemName:current.negative ? "minus" : current.positive ? "heart.fill" : "sparkle")
                .font(.system(size:current.positive ? 13 : 11,weight:.bold))
                .foregroundStyle(current.positive ? Color.pink : Color.indigo).offset(y:12)
            Capsule().fill(Color.indigo).frame(width:4,height:17).rotationEffect(.degrees(15)).offset(x:15,y:-47)
            Image(systemName:"star.fill").font(.system(size:14)).foregroundStyle(.yellow).offset(x:17,y:-58)
            Circle().fill(Color.pink.opacity(0.65)).frame(width:8,height:8).offset(x:-28,y:9)
            Circle().fill(Color.pink.opacity(0.65)).frame(width:8,height:8).offset(x:28,y:9)
        }
    }
    func burst(elapsed:Double,celebrate:Bool) -> some View {
        let progress = min(1,elapsed / 1.5)
        return ZStack {
            ForEach(0..<(celebrate ? 12 : 6),id:\.self){ i in
                let angle = Double(i) * .pi / Double(celebrate ? 6 : 3)
                let radius = 28 + progress * 65
                Image(systemName:i % 2 == 0 ? "sparkle" : "circle.fill")
                    .font(.system(size:13)).foregroundStyle(i % 3 == 0 ? Color.teal : Color.orange)
                    .offset(x:CGFloat(cos(angle)*radius),y:CGFloat(sin(angle)*radius*0.65))
                    .opacity(max(0,1-progress))
            }
        }
    }
}

