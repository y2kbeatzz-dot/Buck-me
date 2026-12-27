import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins
@main struct BuckWatch: App {
    var body:some Scene {WindowGroup{WatchWallet()}}
}
struct WatchWallet:View {
    @AppStorage("handle") var handle = ""
    @State var draft = ""
    @State var error = false
    var code:CGImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(("https://cash.app/$"+handle).utf8)
        guard let img = filter.outputImage else{return nil}
        return CIContext().createCGImage(img,from:img.extent)
    }
    var body:some View {
        ScrollView{
            VStack{
                Text("Buck Me").font(.title3.bold().italic()).foregroundStyle(.purple)
                if !handle.isEmpty,let img = code {
                    Image(decorative:img,scale:1).interpolation(.none).resizable().scaledToFit().padding(13).background(Color.white,in:RoundedRectangle(cornerRadius:12))
                    Text("$"+handle).bold()
                }
                TextField("Cashtag",text:$draft)
                Button("Set my QR"){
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
