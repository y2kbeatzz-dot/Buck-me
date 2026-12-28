import SwiftUI
import UIKit

struct BuckReaction: Identifiable {
    let id: String
    let title: String
    let symbol: String
    let artwork: Bool
    let mature: Bool
}
enum ReactionCatalog {
    static let items: [BuckReaction] = [
        ("cash","Flying cash","💸",true,false),("coin","Gold coin","🪙",true,false),
        ("flame","On fire","🔥",true,false),("diamond","Diamond","💎",true,false),
        ("crown","Crown","👑",true,false),("bolt","Lightning","⚡",true,false),
        ("rich","Feeling rich","🤑",true,false),("skull","Broke","💀",true,false),
        ("heart","Love","❤️",true,false),("cry","Financial pain","😭",true,false),
        ("car","Fast lane","🏎️",true,false),("palm","Paradise","🌴",true,false),
        ("party","Celebration","🎉",true,false),("ice","Cold","🥶",true,false),
        ("bag","Big money","💰",false,false),("goat","Legendary","🐐",false,false),
        ("clown","Questionable purchase","🤡",false,false),("cool","Cool","😎",false,false),
        ("kiss","Kiss","💋",false,false),("devil","Mischief","😈",false,false),
        ("finger","Mature gesture","🖕",false,true)
    ].map { BuckReaction(id:$0.0,title:$0.1,symbol:$0.2,artwork:$0.3,mature:$0.4) }
}

/// Local original stickers and system emoji; no payment status or financial confirmation.
struct StickerStudio: View {
    @AppStorage("stickerFavorites") private var favorites = ""
    @AppStorage("stickerRecents") private var recents = ""
    @AppStorage("reactionMature") private var mature = false
    @AppStorage("motion") private var motion = true
    @AppStorage("motionIntensity") private var intensity = 1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var query = ""
    @State private var filter = "All"
    @State private var selected = "cash"
    @State private var burstID = UUID()
    @State private var playing = false

    private var active: BuckReaction { ReactionCatalog.items.first { $0.id == selected && (mature || !$0.mature) } ?? ReactionCatalog.items[0] }
    private var allowed: Bool { motion && !reduceMotion && !ProcessInfo.processInfo.isLowPowerModeEnabled && intensity > 0 }
    private var saved: [String] { favorites.split(separator:",").map(String.init) }
    private var recent: [String] { recents.split(separator:",").map(String.init) }
    private var filtered: [BuckReaction] {
        ReactionCatalog.items.filter {
            (mature || !$0.mature) &&
            (filter != "Favorites" || saved.contains($0.id)) &&
            (filter != "Recent" || recent.contains($0.id)) &&
            (query.isEmpty || ($0.id + " " + $0.title + " " + $0.symbol).localizedCaseInsensitiveContains(query))
        }
    }

    private func image(_ item: BuckReaction, size: CGFloat) -> some View {
        Group {
            if item.artwork, let artwork = UIImage(named: "sticker_" + item.id) {
                Image(uiImage: artwork).resizable().scaledToFit()
            } else {
                Text(item.symbol).font(.system(size: size * 0.76))
            }
        }.frame(width: size, height: size).accessibilityHidden(true)
    }

    var body: some View {
        Form {
            Section("Reaction preview") {
                VStack(spacing: 12) {
                    ZStack {
                        image(active,size:132)
                        if playing && allowed { CosmeticBurst(symbol: active.symbol, intensity: intensity).id(burstID) }
                    }.frame(maxWidth:.infinity,minHeight:168).accessibilityLabel(active.title)
                    Text(active.title).font(.headline)
                }.frame(maxWidth:.infinity)
                Button("Replay cosmetic burst") {
                    guard allowed else { return }
                    playing = true; burstID = UUID()
                    remember(active.id)
                }.disabled(!allowed)
                ShareLink(item: active.symbol) { Label("Share emoji",systemImage:"square.and.arrow.up") }
                Text("Cosmetic preview only. No money is moved.")
            }
            Section("Library") {
                TextField("Search reactions",text:$query)
                Picker("Filter", selection:$filter) {
                    ForEach(["All","Favorites","Recent"],id:\.self) { Text($0) }
                }.pickerStyle(.segmented)
                Toggle("Mature reactions",isOn:$mature)
                ForEach(filtered) { item in
                    HStack {
                        Button {
                            selected = item.id; playing = false; remember(item.id)
                        } label: { HStack { image(item,size:44); Text(item.title) } }.buttonStyle(.borderless)
                        Spacer()
                        Button {
                            favorites = (saved.contains(item.id) ? saved.filter{$0 != item.id} : saved + [item.id]).joined(separator:",")
                        } label: {
                            Image(systemName:saved.contains(item.id) ? "star.fill" : "star")
                                .accessibilityLabel((saved.contains(item.id) ? "Remove favorite: " : "Add favorite: ") + item.title)
                        }.buttonStyle(.borderless)
                    }
                }
                if filtered.isEmpty { Text("No matching reactions") }
            }
        }.navigationTitle("Emoji Studio")
            .onChange(of:allowed) { if !$0 { playing = false } }
            .onChange(of:mature) { if !$0 && selected == "finger" { selected = "cash"; playing = false } }
    }

    private func remember(_ id: String) {
        recents = ([id] + recent.filter { $0 != id }).prefix(12).joined(separator:",")
    }
}
