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
