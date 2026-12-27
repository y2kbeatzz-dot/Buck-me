import SwiftUI
import CoreImage.CIFilterBuiltins

@main struct BuckMe: App {
    var body: some Scene { WindowGroup { Wallet().preferredColorScheme(.dark) } }
}

struct Wallet: View {
    @AppStorage("tag") var tag = ""
    @AppStorage("saved") var saved = 0.0
    @AppStorage("goal") var goal = 0.0
    @AppStorage("slot") var slot = 0
    @State var flipped = false
    @State var offset = CGSize.zero
    @State var mode = 0
    @State var edit = false
    @State var first = ""
    @State var second = ""
    @State var digits = ""
    @State var error = ""
    @State var request = ""
    @Environment(\.openURL) var openURL
    let names = ["Afterglow","Lagoon","Heatwave"]
    let lime = Color(red:0.92,green:1,blue:0.46)
    let violet = Color(red:0.45,green:0.19,blue:0.91)
    let panel = Color(red:0.16,green:0.11,blue:0.26)
    func value(_ key:String) -> String { UserDefaults.standard.string(forKey:key+String(slot)) ?? "" }
    func cash(_ n:Double) -> String { n.formatted(.currency(code:"USD")) }
    func start(_ n:Int) {
        mode = n
        first = n == 0 ? tag : n == 3 ? String(saved) : ""
        second = n == 0 ? value("name") : n == 3 ? String(goal) : ""
        digits = value("last")
        request = ""
        error = ""
        edit = true
    }
    func qr() -> UIImage {
        let f = CIFilter.qrCodeGenerator()
        f.message = Data("https://cash.app/$\(tag)".utf8)
        guard let out = f.outputImage, let cg = CIContext().createCGImage(out,from:out.extent) else { return UIImage() }
        return UIImage(cgImage:cg)
    }
    func action(_ title:String,_ color:Color,_ task:@escaping () -> Void) -> some View {
        Button(action:task){Text(title).font(.headline).frame(maxWidth:.infinity,minHeight:50).background(color,in:RoundedRectangle(cornerRadius:17)).foregroundStyle(color == lime ? Color.black : Color.white)}
    }
    var card:some View {
        ZStack {
            Image("coast\(slot)").resizable().scaledToFit()
            if flipped {
                Image(uiImage:qr()).interpolation(.none).resizable().scaledToFit().padding(12).background(.white,in:RoundedRectangle(cornerRadius:12)).padding(18).rotation3DEffect(.degrees(180),axis:(0,1,0))
            } else {
                VStack(alignment:.leading){
                    Text("Buck Me").font(.title.bold().italic())
                    Spacer()
                    Text(value("last").isEmpty ? "LINK CARD" : "••••   "+value("last")).font(.title2.bold())
                    Text(value("name").isEmpty ? names[slot] : value("name")).bold().foregroundStyle(lime)
                }.frame(maxWidth:.infinity,alignment:.leading).padding(20)
            }
        }.aspectRatio(1080.0/660,contentMode:.fit).clipShape(RoundedRectangle(cornerRadius:24))
        .rotation3DEffect(.degrees((flipped ? 180.0 : 0.0)+Double(offset.width)/6),axis:(0,1,0))
        .rotation3DEffect(.degrees(-Double(offset.height)/7),axis:(1,0,0))
        .onTapGesture { flip() }
        .simultaneousGesture(DragGesture(minimumDistance:10).onChanged { offset = $0.translation }.onEnded { _ in withAnimation(.spring()){offset = .zero} })
    }
    func flip(){ if tag.isEmpty { start(0) } else { withAnimation(.easeInOut(duration:0.36)){flipped.toggle()} } }
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:16){
                HStack { Text("Buck Me").font(.largeTitle.weight(.black).italic());Spacer();Button("Edit card"){start(0)}.tint(lime) }
                Text(tag.isEmpty ? "Set up your $Cashtag in Edit card" : "$"+tag).foregroundStyle(.secondary)
                card
                HStack { ForEach(0..<3,id:\.self){ i in action(names[i],i == slot ? violet : panel){slot = i; flipped = false} } }
                HStack { action("↗  Pay",lime){start(1)};action("↙  Request",violet){start(tag.isEmpty ? 0 : 2)} }
                action(flipped ? "Show front" : "Show my QR",panel){flip()}
                Text("Family savings").font(.title2.bold())
                Text(cash(saved)+"  /  "+(goal > 0 ? cash(goal) : "Set a goal")).bold().foregroundStyle(lime)
                ProgressView(value:goal > 0 ? min(1,saved/goal) : 0).tint(lime)
                action("Update savings",panel){start(3)}
                Text("Local tracker only. Review payments in Cash App.\nIndependent project by Ksyusha (Ксюша)").font(.footnote).foregroundStyle(.secondary)
            }.padding(20)
        }.background(Color(red:0.06,green:0.04,blue:0.13).ignoresSafeArea()).sheet(isPresented:$edit){ form }
    }
    var form:some View {
        NavigationStack {
            Form {
                TextField(["Your $Cashtag","Recipient $Cashtag","Amount in USD","Saved in USD"][mode],text:$first).textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(mode >= 2 ? .decimalPad : .asciiCapable)
                if mode == 0 {
                    TextField("Card nickname",text:$second)
                    TextField("Optional last four only",text:$digits).keyboardType(.numberPad).onChange(of:digits){ v in digits = String(v.prefix(4)) }
                }
                if mode == 3 { TextField("Goal in USD",text:$second).keyboardType(.decimalPad) }
                if mode == 1 { Text("Check the recipient and enter the amount in Cash App.") }
                if !error.isEmpty { Text(error).foregroundStyle(.red) }
                if request.isEmpty { Button(["Save","Open Cash App","Prepare request","Save"][mode]){submit()} }
                else { Text(request);ShareLink(item:request);Button("Edit amount"){request = ""} }
            }.navigationTitle(["Edit card","Pay","Request","Manual savings"][mode]).toolbar{Button("Close"){edit = false}}
            .onChange(of:first){ _ in request = "" }
        }
    }
    func submit(){
        let name = first.hasPrefix("$") ? String(first.dropFirst()) : first
        if mode < 2 {
            guard name.range(of:"^(?=.*[a-zA-Z])[a-zA-Z0-9]{1,20}$",options:.regularExpression) != nil else {error = "Check Cashtag";return}
            if mode == 0 {
                guard digits.isEmpty || digits.range(of:"^[0-9]{4}$",options:.regularExpression) != nil else {error = "Use four digits or leave blank";return}
                tag = name
                UserDefaults.standard.set(String(second.prefix(21)),forKey:"name"+String(slot))
                UserDefaults.standard.set(digits,forKey:"last"+String(slot))
                flipped = false
            } else if let url = URL(string:"https://cash.app/$"+name){openURL(url)}
        } else {
            func amount(_ s:String) -> Double? {
                let v = s.replacingOccurrences(of:",",with:".")
                return v.range(of:"^[0-9]{1,8}([.][0-9]{1,2})?$",options:.regularExpression) == nil ? nil : Double(v)
            }
            guard let n = amount(first) else {error = "Check amount";return}
            if mode == 2 {
                guard n >= 1 else {error = "Minimum $1";return}
                error = "";request = "Please send \(cash(n)) to $\(tag) via https://cash.app/$\(tag)";return
            }
            guard let g = amount(second) else {error = "Check goal";return}
            saved = n;goal = g
        }
        edit = false
    }
}
