import SwiftUI
import UIKit

/// Standalone offline game. All units here are VIRTUAL BUCKS (VB), never USD.
struct BuckWorld: View {
    @AppStorage("world.state.v1") private var wire = ""
    @AppStorage("world.personality") private var personality = "Classic"
    @AppStorage("motion") private var motion = true
    @AppStorage("motionIntensity") private var intensity = 1
    @AppStorage("vibrate") private var vibrate = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var phase
    @State private var selected = 0
    @State private var effectID = UUID()
    @State private var effect = false
    @State private var effectSymbol = "💸"
    @State private var message = ""
    @State private var reset = false
    @State private var now = WorldState.today
    @State private var liveMessage = ""
    @AppStorage("world.liveActivity") private var worldLive = false

    private let names = ["Sunset Docks", "Signal Arcade", "Chrome Market", "Moonrise Tower"]
    private let jobs = ["Deliver arcade tokens", "Repair a neon sign", "Design a showcase", "Host a rooftop show"]
    private let icons = ["🛟", "🕹️", "💎", "🌙"]
    private let skins = ["Sunset", "Street Chrome", "Diamond", "Night Crown"]
    private let badges = ["🌴", "⚡", "💎", "👑"]
    private let accents: [Color] = [.pink, .cyan, .mint, .purple]
    private let dark = Color(red: 0.07, green: 0.06, blue: 0.14)
    private let neon = Color(red: 0.83, green: 1, blue: 0.42)
    private var model: WorldState { var s = WorldState(wire); s.rollover(now); return s }
    private var allowed: Bool { motion && intensity > 0 && !reduceMotion && !ProcessInfo.processInfo.isLowPowerModeEnabled }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                if !message.isEmpty {
                    Text(message).font(.subheadline.weight(.semibold)).foregroundStyle(neon)

                }
                Button { perform(.daily) } label: {
                    HStack {
                        Text("🎁").font(.title)
                        VStack(alignment: .leading) {
                            Text("Daily drop").font(.headline)
                            Text(model.daily == 1 ? "Claimed · resets at 00:00 UTC" : "+50 VB · +10 XP").font(.caption)
                        }
                        Spacer()
                        Text(model.daily == 1 ? "✓" : "CLAIM").bold()
                    }.padding(14).frame(maxWidth: .infinity)
                        .foregroundStyle(dark).background(neon, in: RoundedRectangle(cornerRadius: 15))
                }.buttonStyle(.plain).disabled(model.daily == 1 || now < model.day)
                Text("SEABRIGHT CITY").font(.title2.weight(.black))
                Text("Pick a district to see its job.").font(.subheadline).foregroundStyle(.secondary)
                city
                VStack(alignment: .leading, spacing: 8) {
                    Text(names[selected]).font(.title2.bold()).foregroundStyle(accents[selected])
                    Text(jobs[selected]).font(.headline)
                    if model.unlocked(selected) {
                        Text("+\(WorldState.reward[selected]) VB · +20 XP · once per UTC day")
                            .font(.caption).foregroundStyle(.secondary)
                    } else {
                        Text("Unlocks at \(WorldState.requiredXP[selected]) XP").font(.caption)
                    }
                    Button(model.completed(selected) ? "Job completed" : "Complete fictional job") { perform(.job(selected)) }
                        .buttonStyle(.borderedProminent).tint(neon).foregroundStyle(dark)
                        .disabled(!model.unlocked(selected) || model.completed(selected) || now < model.day)
                }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
                Text("COSMETIC SHOP").font(.title2.weight(.black))
                ForEach(0..<skins.count, id: \.self) { i in
                    HStack(spacing: 12) {
                        Text(badges[i]).font(.largeTitle)
                        VStack(alignment: .leading) {
                            Text(skins[i]).bold()
                            Text(model.owns(i) ? (model.equipped == i ? "Equipped" : "Owned") : "\(WorldState.price[i]) VB")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button(model.equipped == i ? "ON" : model.owns(i) ? "Equip" : "Unlock") { perform(.cosmetic(i)) }
                            .buttonStyle(.bordered).tint(neon)
                            .disabled(model.equipped == i || (!model.owns(i) && model.credits < WorldState.price[i]))
                    }.padding(12).background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 13))
                }
                if #available(iOS 16.2, *) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("LIVE ACTIVITY").font(.headline)
                        Text("Show fictional game progress on the Lock Screen and Dynamic Island on supported iPhones. No financial records are displayed.").font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Button("Start / refresh") {
                                worldLive = true
                                publishActivity("Exploring Seabright City", start: true)
                            }.buttonStyle(.borderedProminent).tint(neon).foregroundStyle(dark)
                            Button("Stop", role: .destructive) {
                                worldLive = false
                                Task { await WorldLiveActivity.stop(); liveMessage = "Live Activity stopped" }
                            }.buttonStyle(.bordered)
                        }
                        if !liveMessage.isEmpty { Text(liveMessage).font(.caption) }
                    }.padding(12).background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 13))
                }
                Text("PERSONALITY").font(.headline)
                Picker("World messages", selection: $personality) {
                    ForEach(["Classic", "Chaotic", "Silent"], id: \.self) { Text($0) }
                }.pickerStyle(.segmented)
                HStack {
                    Button("Refresh daily jobs") { refresh() }
                    Spacer()
                    Button("Reset game", role: .destructive) { reset = true }
                }.font(.footnote)
                Text("Virtual Bucks are fictional, non-transferable and cannot be purchased, withdrawn or redeemed. Progress lives on this device only.")
                    .font(.footnote).foregroundStyle(.secondary)
            }.padding(16)
        }
        .background(dark.ignoresSafeArea())
        .foregroundStyle(.white)
        .preferredColorScheme(.dark)
        .navigationTitle("Buck World")
        .navigationBarTitleDisplayMode(.inline)
        .overlay { if effect && allowed { CosmeticBurst(symbol: effectSymbol, intensity: intensity).id(effectID) } }
        .onAppear { refresh() }
        .onChange(of: phase) { if $0 == .active { refresh() } else { effect = false } }
        .onChange(of: allowed) { if !$0 { effect = false } }
        .alert("Reset fictional progress?", isPresented: $reset) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) { wire = WorldState().encoded; selected = 0; message = "Game reset"; effect = false; refresh(); worldLive = false; if #available(iOS 16.2, *) { Task { await WorldLiveActivity.stop() } } }
        } message: { Text("This only deletes Buck World credits, XP and cosmetics. Your financial records are not affected.") }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text("BUCK\nWORLD").font(.system(size: 33, weight: .black, design: .rounded)).italic()
                Spacer()
                Text(badges[model.equipped]).font(.system(size: 52)).accessibilityLabel(skins[model.equipped] + " equipped")
            }
            Text("FICTIONAL GAME • NOT REAL MONEY").font(.caption2.bold()).foregroundStyle(neon)
            Text("\(model.credits.formatted()) VB").font(.system(size: 39, weight: .black, design: .rounded))
                .minimumScaleFactor(0.55).monospacedDigit().foregroundStyle(neon)
            Text("LEVEL \(model.level)   /   \(model.xp) XP").font(.subheadline.bold())
            ProgressView(value: Double(model.xp % 40), total: 40).tint(neon)
        }.padding(18).background(
            LinearGradient(colors: [accents[model.equipped].opacity(0.55), dark, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 20)
        )
    }

    private var city: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            ForEach(0..<names.count, id: \.self) { i in
                Button { selected = i } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack { Text(icons[i]).font(.title); Spacer(); Image(systemName: model.unlocked(i) ? (model.completed(i) ? "checkmark.circle.fill" : "location.fill") : "lock.fill") }
                        Text(names[i]).font(.headline).lineLimit(2)
                        Text(model.unlocked(i) ? (model.completed(i) ? "Complete" : "Open") : "\(WorldState.requiredXP[i]) XP")
                            .font(.caption.bold())
                    }.padding(13).frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
                        .background(accents[i].opacity(selected == i ? 0.3 : 0.13), in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(selected == i ? accents[i] : .clear, lineWidth: 2))
                        .foregroundStyle(.white)
                }.buttonStyle(.plain).accessibilityAddTraits(selected == i ? .isSelected : [])
            }
        }
    }


    @available(iOS 16.2, *)
    private func publishActivity(_ event: String, start: Bool) {
        let snapshot = model
        Task { @MainActor in
            do {
                guard worldLive else { return }
                try await WorldLiveActivity.publish(event: event, level: snapshot.level, xp: snapshot.xp, start: start)
                if worldLive && start { liveMessage = "Live Activity requested · check Lock Screen or Dynamic Island" }
            } catch {
                worldLive = false
                liveMessage = error.localizedDescription
            }
        }
    }

    private enum Move { case daily, job(Int), cosmetic(Int) }
    private func refresh() { now = WorldState.today; var s = WorldState(wire); s.rollover(now); wire = s.encoded }
    private func perform(_ move: Move) {
        now = WorldState.today
        var s = WorldState(wire)
        let success: Bool
        let label: String
        let symbol: String
        switch move {
        case .daily: success = s.claim(now); label = "Daily drop claimed · +50 VB"; symbol = "💸"
        case .job(let i): success = s.job(i, now); label = "Job complete · +\(WorldState.reward[i]) VB"; symbol = "🤑"
        case .cosmetic(let i):
            let owned = s.owns(i)
            success = s.equipOrBuy(i); label = owned ? "Cosmetic equipped" : "Cosmetic unlocked"; symbol = badges[i]
        }
        wire = s.encoded
        guard success else { message = "Unavailable. Check the job, day or cosmetic cost."; return }
        message = personality == "Chaotic" ? label + " · Certified neon menace!" : label
        if worldLive, #available(iOS 16.2, *) {
            let activityEvent: String
            switch move {
            case .daily: activityEvent = "Daily drop claimed"
            case .job: activityEvent = "City job completed"
            case .cosmetic: activityEvent = "Cosmetic updated"
            }
            publishActivity(activityEvent, start: false)
        }
        if personality == "Silent" { effect = false; return }
        if vibrate { UISelectionFeedbackGenerator().selectionChanged() }
        if allowed { effectSymbol = symbol; effectID = UUID(); effect = true }
    }
}
