import SwiftUI

/// Local cosmetic previews: never a payment status or financial confirmation.
struct StickerStudio: View {
    private let stickers = ["cash", "coin", "flame", "diamond", "crown", "bolt"]
    @AppStorage("stickerFavorites") private var favorites = ""
    @AppStorage("motion") private var motion = true
    @AppStorage("motionIntensity") private var intensity = 1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var query = ""
    @State private var onlyFavorites = false
    @State private var selected = "cash"
    @State private var pulse = false

    private var allowed: Bool { motion && !reduceMotion && !ProcessInfo.processInfo.isLowPowerModeEnabled && intensity > 0 }
    private var saved: [String] { favorites.split(separator:",").map(String.init) }
    private var filtered: [String] {
        stickers.filter { (!onlyFavorites || saved.contains($0)) && (query.isEmpty || $0.localizedCaseInsensitiveContains(query)) }
    }

    var body: some View {
        Form {
            Section("Original sticker preview") {
                Image("sticker_" + selected)
                    .resizable().scaledToFit().frame(maxWidth: 120, maxHeight: 120)
                    .scaleEffect(pulse ? (intensity == 2 ? 1.22 : 1.10) : 1)
                    .rotationEffect(.degrees(pulse ? -8 : 0))
                    .frame(maxWidth: .infinity, minHeight: 155)
                    .accessibilityLabel(selected.capitalized + " sticker")
                Button("Replay cosmetic effect") {
                    guard allowed else { return }
                    withAnimation(.easeOut(duration:0.18)) { pulse = true }
                    DispatchQueue.main.asyncAfter(deadline:.now()+0.2) {
                        withAnimation(.spring(response:0.3, dampingFraction:0.75)) { pulse = false }
                    }
                }.disabled(!allowed || pulse)
                Text("Preview only. No money is moved.")
            }
            Section("Library") {
                TextField("Search stickers",text:$query)
                Toggle("Favorites only",isOn:$onlyFavorites)
                ForEach(filtered,id:\.self) { id in
                    HStack {
                        Button { selected = id; pulse = false } label: {
                            HStack { Image("sticker_" + id).resizable().scaledToFit().frame(width:44,height:44); Text(id.capitalized) }
                        }.buttonStyle(.borderless)
                        Spacer()
                        Button {
                            favorites = (saved.contains(id) ? saved.filter{$0 != id} : saved + [id]).joined(separator:",")
                        } label: {
                            Image(systemName:saved.contains(id) ? "star.fill" : "star").accessibilityLabel(saved.contains(id) ? "Remove favorite" : "Add favorite")
                        }.buttonStyle(.borderless)
                    }
                }
                if filtered.isEmpty { Text("No matching stickers") }
            }
        }.navigationTitle("Emoji Studio")
            .onChange(of:allowed) { active in if !active { pulse = false } }
    }
}
