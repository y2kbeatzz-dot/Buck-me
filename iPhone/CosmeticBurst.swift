import SwiftUI

/// A short, local-only burst. Does not know about payments or the manual ledger.
struct CosmeticBurst: View {
    let symbol: String
    let intensity: Int
    @State private var progress: CGFloat = 0

    var body: some View {
        ZStack {
            ForEach(0..<(intensity == 2 ? 18 : 10), id: \.self) { i in
                let angle = Double(i) * 2.399963
                let radius = CGFloat(42 + (i % 5) * 17)
                Text(i % 3 == 0 ? symbol : (i % 2 == 0 ? "✦" : "●"))
                    .font(.system(size: CGFloat(16 + i % 4 * 4), weight: .black))
                    .foregroundStyle(i % 2 == 0 ? Color.yellow : Color.mint)
                    .rotationEffect(.degrees(Double(progress) * Double((i % 2 == 0 ? 1 : -1) * (45 + i * 6))))
                    .offset(x: CGFloat(cos(angle)) * radius * progress,
                            y: CGFloat(sin(angle)) * radius * progress - progress * 20)
                    .opacity(Double(1 - progress))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) { progress = 1 }
        }
    }
}
