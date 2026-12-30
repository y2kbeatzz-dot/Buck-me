import SwiftUI
import PassKit
import UniformTypeIdentifiers
import CoreMotion
import PhotosUI
import LocalAuthentication
import CoreImage.CIFilterBuiltins

@main struct BuckMe: App {
    var body: some Scene { WindowGroup { BMRoot() } }
}

struct Wallet: View {
    @AppStorage("tag") var tag = ""
    @AppStorage("bucket") var bucket = 0
    @AppStorage("progression") var progression = true
    @AppStorage("bio") var bio = ""
    @AppStorage("pronouns") var pronouns = ""
    @AppStorage("badge") var badge = "✦"
    @State var contactSearch = ""
    @State var goalVersion = 0
    @State private var savingsMethod = 0
    @State private var reaction: BMReaction = .idle
    @State private var reactionDate = Date.distantPast
    @AppStorage("portraitOne") private var portraitOne = 0
    @AppStorage("portraitTwo") private var portraitTwo = 1
    var goalBase: Double { goal > 0 ? goal : 5000 }
    var milestones: [Double] { [1.0,20,100,200,400].map { goalBase * $0 } }
    var peakSaved: Double { max(saved, UserDefaults.standard.double(forKey:key("peakSaved"))) }
    var savingsLevel: Int { milestones.filter { peakSaved >= $0 }.count }
    var targetGoal: Double { progression ? (milestones.first { peakSaved < $0 } ?? milestones.last ?? goalBase) : goal }
    var remaining: Double { max(0,targetGoal-saved) }
    var savingsRatio: Double { targetGoal > 0 ? min(1,max(0,saved/targetGoal)) : 0 }
    private func react(_ event: BMReaction) {
        reaction = event; reactionDate = Date()
        if vibrate {
            if event == .milestone { UINotificationFeedbackGenerator().notificationOccurred(.success) }
            else { UIImpactFeedbackGenerator(style:.light).impactOccurred() }
        }
    }
    let buckets = ["Family savings","Vacation","Emergency fund","Gaming setup","Christmas","Car"]
    func key(_ field:String)->String { bucket == 0 ? field : field + String(bucket) }
    var saved:Double { UserDefaults.standard.double(forKey:key("saved")) }
    var goal:Double { UserDefaults.standard.double(forKey:key("goal")) }
    var pot:String {UserDefaults.standard.string(forKey:key("pot")) ?? buckets[bucket]}
    var potBinding:Binding<String> {Binding(get:{pot},set:{UserDefaults.standard.set($0,forKey:key("pot"));goalVersion += 1})}
    var savedTotal:Double { (0...5).reduce(0.0){$0 + UserDefaults.standard.double(forKey:$1 == 0 ? "saved" : "saved"+String($1))} }
    var xp:Int { (tag.isEmpty ? 0:10) + (limit > 0 ? 10:0) + (rows.isEmpty ? 0:10) + (goal > 0 ? 10:0) + (progression ? savingsLevel * 60:0) }

    @AppStorage("slot") var slot = 0
    @State var flipped = false
    @State private var designing = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    private var allowsMotion: Bool { motion && !systemReduceMotion }
    private func selectDesign(_ index: Int) {
        guard names.indices.contains(index) else { return }
        if index != slot {
            slot = index
            if vibrate { UISelectionFeedbackGenerator().selectionChanged() }
        }
        flipped = false
    }
    @GestureState(resetTransaction:Transaction(animation:.spring(response:0.30,dampingFraction:0.82))) private var offset = CGSize.zero
    @State var mode = 0
    @State var edit = false
    @State var first = ""
    @State var second = ""
    @State var digits = ""
    @State var error = ""
    @State var message = ""
    @State var request = ""
    @Environment(\.openURL) var openURL
    let names = ["Neon Nights", "Ocean Drive", "Heatwave", "Midnight Chrome", "Millionaire", "Lavender Dreams", "Vice Sunset", "Blackout", "Blood Money", "Cotton Candy", "Florida Fever", "Diamond District", "Phantom", "Cyber Circuit", "Gothic Rose", "999", "Paradise Lost", "Hologram", "Retro Wave", "Ksyusha Edition"]
    let themes = ["Buck Me Classic", "Vice Purple", "Miami Sunset", "Neon Paradise", "Tropical Nights", "Cyberpunk", "Midnight Black", "Gothic Romance", "Lavender Blush", "Angelic", "Retro Arcade", "Ocean Breeze", "Bubblegum Pink", "Christmas", "Halloween", "Ksyusha Special Edition"]
    @AppStorage("gyro") var gyro = false
    @State var inspect = false
    @State var taps = 0
    let lime = Color(red:0.92,green:1,blue:0.46)
    var tone:Int { [0x7536e9,0x9945ff,0xda4162,0x008565,0x14768c,0x4157ed,0x24242c,0x882039,0x9462c3,0x477daa,0xbe38aa,0x007f96,0xd53d92,0x19734a,0xbd510d,0xa137ce][theme] }
    var violet:Color { Color(red:Double((tone >> 16) & 255)/255,green:Double((tone >> 8) & 255)/255,blue:Double(tone & 255)/255) }
    let panel = Color(red:0.16,green:0.11,blue:0.26)
    func value(_ key:String) -> String { UserDefaults.standard.string(forKey:key+String(slot)) ?? "" }
    func cash(_ n:Double) -> String { n.formatted(.currency(code:"USD").locale(Locale(identifier:"en_US")).precision(.fractionLength(n.rounded() == n ? 0 : 2))) }
    func start(_ n:Int) {
        message = ""
        mode = n
        savingsMethod = 0
        first = n == 0 ? tag : ""
        second = n == 0 ? value("name") : n == 3 ? String(progression ? goalBase : goal) : ""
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
        Color.clear.aspectRatio(inspect ? 1080.0/660 : 1.86,contentMode:.fit).overlay {
            ZStack {
            skin.rotation3DEffect(.degrees(flipped ? 180 : 0),axis:(0,1,0))
            if !tag.isEmpty {
                Image(uiImage:qr()).interpolation(.none).resizable().scaledToFit().padding(12).background(.white,in:RoundedRectangle(cornerRadius:12)).padding(18).modifier(CardTurn(angle:flipped ? 180 : 0,back:true))
            }
            Group {
                VStack(alignment:.leading){
                    HStack {
                        Text("buckme").font(.system(size:19,weight:.semibold,design:.rounded))
                        Spacer()
                        if !hide && value("last").count == 4 {
                            Text("•••• "+value("last")).font(.subheadline.monospacedDigit())
                        }
                    }
                    Spacer()
                    Text(masked(total(rows))).font(.system(size:42,weight:.black,design:.rounded)).lineLimit(1).minimumScaleFactor(0.42).frame(maxWidth:.infinity,alignment:.trailing)
                    Spacer()
                    Label("Checking Account · Manual",systemImage:"creditcard").font(.subheadline.bold()).padding(7).frame(maxWidth:.infinity,alignment:.leading).overlay(Capsule().stroke(.white.opacity(0.7)))
                    if inspect {
                    Text(value("name").isEmpty ? names[slot] : value("name")).bold().foregroundStyle(lime)}
                }.frame(maxWidth:.infinity,alignment:.leading).padding(12).foregroundStyle(.white).shadow(color:.black.opacity(0.32),radius:2)
            }
            .modifier(CardTurn(angle:flipped ? 180 : 0,back:false))
            }
        }.clipShape(RoundedRectangle(cornerRadius:24)).overlay(RoundedRectangle(cornerRadius:24).stroke(panel,lineWidth:1.4))
        .rotation3DEffect(.degrees(allowsMotion ? min(18,max(-18,Double(offset.width)/6)) : 0),axis:(0,1,0))
        .rotation3DEffect(.degrees(allowsMotion ? min(16,max(-16,-Double(offset.height)/7)) : 0),axis:(1,0,0))
        .onTapGesture { flip() }
        .accessibilityLabel(flipped ? "Payment QR for " + names[slot] : names[slot] + " checking card, manual balance " + masked(total(rows)))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { flip() }
        .accessibilityAction(named: Text("Choose design")) { designing = true }
        .simultaneousGesture(DragGesture(minimumDistance:10)
            .updating($offset) { value, state, _ in if allowsMotion { state = value.translation } }
            .onEnded { e in
                let x = e.translation.width
                let y = e.translation.height
                let predicted = e.predictedEndTranslation.width
                let delta = BMDesignInteraction.swipeDelta(x:Double(x),y:Double(y),predictedX:Double(predicted))
                withAnimation(allowsMotion ? .spring(response:0.30,dampingFraction:0.82) : nil) {
                    if delta != 0 { selectDesign(BMDesignInteraction.wrapped(slot,delta:delta,count:names.count)) }
                }
            })
    }
    func flip(){ if tag.isEmpty { start(0) } else { if vibrate { UIImpactFeedbackGenerator(style:.light).impactOccurred() };withAnimation(allowsMotion ? .easeInOut(duration:0.3) : nil){flipped.toggle()} } }
    @Environment(\.scenePhase) var phase
    @AppStorage("lock") var lock = false
    @AppStorage("hide") var hide = false
    @AppStorage("vibrate") var vibrate = true
    @AppStorage("motion") var motion = true
    @AppStorage("theme") var theme = 0
    @AppStorage("alias") var alias = ""

    @AppStorage("budget") var budget = ""
    @AppStorage("people") var people = ""
    @State var rows:[Item] = []
    @State var storageIssue = false
    @State var ready = false
    @AppStorage("shine") var shine = 0.65
    @State var code = ""
    @State var paySetup = false
    @State var previewMesh = false
    @State var liveMessage = ""
    @State var unlocked = false
    @State var feedback = ""
    @State var tab = 0
    @State var query = ""
    @State var editingID:UUID?
    @State var scope = 0
    @State var note = ""
    @State var entry = ""
    @State var income = false
    @State var category = "Food"
    @State var when = Date()
    @State var person = ""
    @State var split = ""
    @State var count = 2
    @State var deleting: Item?
    @State var revision = 0
    @State var photo: PhotosPickerItem?
    @State var busy = false
    @State var auth: LAContext?
    let categories = ["Food","Rent","Travel","Games","Bills","Work","Other"]
    struct Item: Codable,Identifiable {
        var id = UUID()
        var date:Date
        var title:String
        var group:String
        var cents:Int
    }
    func loadRecords(){
        let d = UserDefaults.standard
        do {
            if let sealed = d.data(forKey:"sealedLedger"){
                rows = try JSONDecoder().decode([Item].self,from:Vault.decrypt(sealed))
            }else if let old = d.data(forKey:"records"),!old.isEmpty{
                let list = try JSONDecoder().decode([Item].self,from:old)
                guard write(list) else {storageIssue = true;return}
            }
            d.removeObject(forKey:"records")
            ready = true;storageIssue = false
        }catch{storageIssue = true}
    }
    @discardableResult func write(_ list:[Item])->Bool{
        do {
            let data = try JSONEncoder().encode(list)
            let sealed = try Vault.encrypt(data)
            guard try Vault.decrypt(sealed) == data else {throw CocoaError(.fileWriteUnknown)}
            UserDefaults.standard.set(sealed,forKey:"sealedLedger")
            rows = list
            return true
        }catch{feedback = "Unable to save securely. Your previous records are unchanged.";return false}
    }
    var month:[Item]{rows.filter{Calendar.current.isDate($0.date,equalTo:Date(),toGranularity:.month)}}
    func total(_ list:[Item])->Double { Double(list.reduce(0){$0 + $1.cents})/100 }
    func amountValue(_ s:String)->Double? {
        let text = s.replacingOccurrences(of:",",with:".")
        return text.range(of:"^[0-9]{1,8}([.][0-9]{1,2})?$",options:.regularExpression) == nil ? nil : Double(text)
    }
    var contacts:[String]{people.split(separator:",").map(String.init)}
    func masked(_ n:Double)->String { hide ? "••••" : cash(n) }
    var spending:Double { -total(month.filter{$0.cents < 0}) }
    var limit:Double { amountValue(budget) ?? 0 }
    func verify(_ enabling:Bool){
        let c = LAContext()
        auth = c
        c.evaluatePolicy(.deviceOwnerAuthentication, localizedReason:"Unlock Buck Me"){ ok,_ in
            DispatchQueue.main.async {
                guard auth === c else {return}
                auth = nil
                if ok { unlocked = true;lock = true;feedback = "" }
                else {feedback = "Unlock failed. Check device security and retry."}
            }
        }
    }
    func photoURL(_ index:Int)->URL {
        FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("skin\(index).jpg")
    }
    @ViewBuilder var skin:some View {
        if let custom = UIImage(contentsOfFile:photoURL(slot).path) {
            Color.black.overlay(Image(uiImage:custom).resizable().scaledToFill()).clipped()
              .overlay(LinearGradient(colors:[.black.opacity(0.4),.clear,.black.opacity(0.8)],startPoint:.top,endPoint:.bottom))
        } else { BMFace(index:slot) }
    }
    var savingsTile:some View {
        VStack(spacing:7){
            Button{start(3)} label:{
                VStack(spacing:7){
                    BMMascot(level:progression ? savingsLevel : 0,event:reaction,eventDate:reactionDate,animate:allowsMotion)
                        .frame(maxWidth:.infinity).frame(height:176).clipShape(RoundedRectangle(cornerRadius:14))
                    Text(masked(saved)).font(.title.bold()).foregroundStyle(violet)
                    ProgressView(value:savingsRatio).tint(violet).padding(.horizontal,28)
                    if progression { BMMilestoneRow(level:savingsLevel,accent:violet) }
                    Text(targetGoal <= 0 ? "Set your first goal" : remaining > 0 ? masked(remaining)+" to next goal" : "Goal complete").font(.subheadline)
                    if progression { Text(BMMascot.tierName(savingsLevel)).font(.caption.bold()).foregroundStyle(violet) }
                }
            }
            Menu {
                ForEach(buckets.indices,id: \.self){i in Button(buckets[i]){bucket = i}}
            } label:{
                HStack {Image(systemName:"tray.full");Text(pot.isEmpty ? buckets[bucket] : pot);Spacer();Image(systemName:"chevron.down")}.padding(10).overlay(Capsule().stroke(.gray.opacity(0.6)))
            }
        }.buttonStyle(.plain).foregroundStyle(panel).padding(10).background(.white,in:RoundedRectangle(cornerRadius:20)).id(goalVersion)
    }
    @State var perks = false
    private var designControls: some View {
                HStack(spacing:10) {
                    Button { selectDesign(BMDesignInteraction.wrapped(slot,delta:-1,count:names.count)) } label: {
                        Image(systemName:"chevron.left").frame(width:44,height:44)
                    }.accessibilityLabel("Previous card design")
                    Button { designing = true } label: {
                        HStack(spacing:8) {
                            VStack(alignment:.leading,spacing:3) {
                                Text(names[slot]).font(.headline).lineLimit(1)
                                Text("Card \(slot+1) of \(names.count)").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer(minLength:4)
                            Image(systemName:"square.stack").font(.title3)
                        }.padding(.horizontal,10).frame(minHeight:48)
                    }.accessibilityLabel("Choose card design, " + names[slot])
                    Button { selectDesign(BMDesignInteraction.wrapped(slot,delta:1,count:names.count)) } label: {
                        Image(systemName:"chevron.right").frame(width:44,height:44)
                    }.accessibilityLabel("Next card design")
                }.buttonStyle(.plain).foregroundStyle(violet)
                    .padding(4).background(.white,in:RoundedRectangle(cornerRadius:19))
    }
    var dashboard: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:12){
                HStack {
                    BMMark().frame(width:29,height:32).accessibilityLabel("Buck Me").onTapGesture{taps += 1;if taps == 7 {slot = 19;taps = 0;flipped = false}}
                    Spacer()
                    Button{hide.toggle()}label:{Image(systemName:hide ? "eye.slash":"eye").frame(width:44,height:44)}.accessibilityLabel(hide ? "Reveal amounts":"Hide amounts")
                    Button{tab = 3}label:{
                        HStack(spacing:-8){
                            BMAvatar(index:portraitOne).frame(width:35,height:35).overlay(Circle().strokeBorder(.white,lineWidth:2))
                            BMAvatar(index:portraitTwo).frame(width:35,height:35).overlay(Circle().strokeBorder(.white,lineWidth:2))
                        }.frame(height:44)
                    }.accessibilityLabel("Customize profile portraits")
                }.foregroundStyle(violet).background(Color.white.padding(.horizontal,-20))
                card.id(revision).modifier(Drift(active:gyro && allowsMotion && !flipped && !inspect))
                    .contextMenu {
                        Button("Inspect card"){inspect = true}
                        Button("Edit card"){start(0)}
                        Button("Card artwork"){tab = 3}
                        Button("Customize"){tab = 3}
                        if !tag.isEmpty {Button("Copy link"){UIPasteboard.general.string = "https://cash.app/$"+tag}}
                    }
                    .fullScreenCover(isPresented:$inspect){
                        VStack{HStack{Text(names[slot]).bold();Spacer();Button("Close"){inspect = false}};Spacer();card;Spacer()}.padding()
                    }
                designControls
                savingsTile
                DisclosureGroup("✦    Perks",isExpanded:$perks){
                    Text(progression ? "★  "+String(xp)+" XP · "+(xp >= 100 ? "Goal champion" : "Saver") : "Progression is off")
                    Button("Browse designs"){tab = 3}.padding(8)
                }.padding(14).background(.white,in:RoundedRectangle(cornerRadius:13)).foregroundStyle(panel).tint(violet)
                HStack {action("↗ Pay",lime){start(1)};action("↙ Request",violet){start(tag.isEmpty ? 0 : 2)}}
                action("Buck Me pass · Apple Wallet",panel){paySetup = true}
                    .sheet(isPresented:$paySetup){NavigationStack{BMSetup().toolbar{Button("Close"){paySetup = false}}}}
                action(flipped ? "Show front" : "Show my QR",panel){flip()}
                VStack(alignment:.leading,spacing:14){
                action("Edit card",panel){start(0)}
                Text([badge,alias,pronouns,tag.isEmpty ? "Set up your $Cashtag" : "$"+tag].filter{!$0.isEmpty}.joined(separator:"   ·   ")).foregroundStyle(.secondary)
                if !bio.isEmpty {Text(bio).font(.caption).lineLimit(3)}
                HStack{Text("This month").font(.title2.bold());Spacer();Button(hide ? "Reveal":"Hide"){hide.toggle()}}
                Text(masked(total(month))).font(.largeTitle.bold()).foregroundStyle(lime)
                Text("Net of your manual entries").font(.caption)
                HStack{Text("In  "+masked(total(month)+spending));Spacer();Text("Out  "+masked(spending))}
                if limit > 0 { ProgressView(value:min(1,spending/limit)).tint(lime);Text("Budget left  "+masked(limit-spending)) }
                if !rows.isEmpty {
                    Text("Recent activity").font(.headline)
                    ForEach(rows.prefix(3)){r in
                        HStack { Text(r.title.isEmpty ? r.group : r.title).lineLimit(1);Spacer();Text(masked(Double(r.cents)/100)) }
                    }
                }
                action("Record activity",panel){tab = 1}
                Picker("Savings pot",selection:$bucket){ForEach(buckets.indices,id: \.self){i in Text(buckets[i]).tag(i)}}.pickerStyle(.menu)
                Text(pot.isEmpty ? "Savings" : pot).font(.title2.bold()).id(goalVersion)
                Text("All pots  "+masked(savedTotal)).font(.caption)
                if progression {Text("★  "+String(xp)+" XP · "+(xp >= 100 ? "Goal champion" : "Saver")).foregroundStyle(lime)}
                Text(masked(saved)+"  /  "+(targetGoal > 0 ? masked(targetGoal) : "Set a goal")).bold().foregroundStyle(lime)
                ProgressView(value:savingsRatio).tint(lime)
                if progression { BMMilestoneRow(level:savingsLevel,accent:lime) }
                if targetGoal > 0 && remaining == 0 {Label("Goal reached",systemImage:"star.fill").foregroundStyle(lime)}
                action("Update savings",panel){start(3)}
                if #available(iOS 16.1,*) {
                    HStack{
                        Button("Show % live"){
                            Task{do{try await LiveGoal.update(bucket,saved,targetGoal,start:true);liveMessage = "Progress visible on Lock Screen"}catch{liveMessage = "Live Activities unavailable"}}
                        }.disabled(targetGoal <= 0 || hide)
                        Spacer()
                        Button("End live"){Task{try? await LiveGoal.update(bucket,0,0,start:true);liveMessage = ""}}
                    }
                    if !liveMessage.isEmpty {Text(liveMessage).font(.caption)}
                }
                Text("Local tracker only. Review payments in Cash App.").font(.footnote).foregroundStyle(.secondary)
                }.padding().background(panel,in:RoundedRectangle(cornerRadius:20)).environment(\.colorScheme,.dark)
            }.padding(.horizontal,16).padding(.bottom,28)
        }.background(violet.opacity(0.065).background(Color.white).ignoresSafeArea()).toolbarBackground(.white,for:.tabBar).toolbarColorScheme(.light,for:.tabBar).toolbarBackground(.visible,for:.tabBar)
    }
    var filtered:[Item] {
        (scope == 0 ? rows : month).filter{query.isEmpty || ($0.title+" "+$0.group).localizedCaseInsensitiveContains(query)}.sorted{$0.date > $1.date}
    }
    var activity:some View {
        NavigationStack{
            List{
                Section("Manual entry"){
                    Picker("Type",selection:$income){Text("Expense").tag(false);Text("Income").tag(true)}.pickerStyle(.segmented)
                    TextField("Amount (USD)",text:$entry).keyboardType(.decimalPad)
                    TextField("Note",text:$note)
                    ReadReceipt(amount:$entry,note:$note)
                    Picker("Category",selection:$category){ForEach(categories,id:\.self){Text($0)}}
                    DatePicker("Date",selection:$when,in:...Date(),displayedComponents:.date)
                    Button(editingID == nil ? "Save entry" : "Save changes"){
                        guard let n = amountValue(entry),n > 0 else {feedback = "Enter a positive dollar amount";return}
                        let updated = Item(id:editingID ?? UUID(),date:when,title:String(note.prefix(80)),group:category,cents:Int((n*100).rounded())*(income ? 1 : -1))
                        let isNew = editingID == nil
                        guard write([updated]+rows.filter{$0.id != editingID}) else{return}
                        if isNew { react(income ? .income : .expense) }
                        editingID = nil
                        note = "";entry = "";query = "";scope = 0;feedback = "Entry saved"
                    }
                    if editingID != nil {Button("Cancel edit"){editingID = nil;entry = "";note = ""}}
                    if !feedback.isEmpty {Text(feedback)}
                }
                if feedback == "Entry saved" && reaction != .idle {
                    BMMascot(level:progression ? savingsLevel : 0,event:reaction,eventDate:reactionDate,animate:allowsMotion)
                        .frame(height:140).clipShape(RoundedRectangle(cornerRadius:12))
                }
                Section("Expenses this month"){
                    if !hide && limit > 0 && spending >= limit { Text("Monthly budget reached").foregroundStyle(.orange) }
                    if spending == 0 {Text("No expenses recorded")}
                    ForEach(categories,id:\.self){c in
                        let n = -total(month.filter{$0.group == c && $0.cents < 0})
                        if n > 0 {VStack{HStack{Text(c);Spacer();Text(masked(n))};ProgressView(value:n/spending).tint(lime)}}
                    }
                }
                Section("Activity"){
                    Picker("Period",selection:$scope){Text("All").tag(0);Text("This month").tag(1)}.pickerStyle(.segmented)
                    TextField("Search notes or category",text:$query)
                    ForEach(filtered){r in
                        HStack{VStack(alignment:.leading){Text(r.title.isEmpty ? r.group : r.title);Text(r.group+" · "+r.date.formatted(date:.abbreviated,time:.omitted)).font(.caption)};Spacer();Text(masked(Double(r.cents)/100))}
                        .swipeActions(edge:.leading){Button("Edit"){editingID = r.id;entry = String(format:"%.2f",Double(abs(r.cents))/100);note = r.title;category = r.group;income = r.cents > 0;when = r.date;feedback = "Editing selected record"}}
                        .swipeActions{Button("Delete",role:.destructive){deleting = r}}
                    }
                    if !filtered.isEmpty && !hide {
                        ShareLink(item:filtered.map{ $0.date.ISO8601Format()+" • "+$0.group+" • "+$0.title+" • "+cash(Double($0.cents)/100) }.joined(separator:"\n")){Text("Share filtered report")}
                    }
                }
            }.navigationTitle("Activity").alert("Remove this entry?",isPresented:Binding(get:{deleting != nil},set:{if !$0{deleting = nil}})){
                Button("Delete",role:.destructive){write(rows.filter{$0.id != deleting?.id});editingID = nil;entry = "";note = ""};Button("Cancel",role:.cancel){}
            }
        }
    }
    var friends:some View {
        NavigationStack {Form{
            NavigationLink("Apple Wallet setup"){BMSetup()}
            Section("Split a bill"){
                TextField("Total in USD",text:$split).keyboardType(.decimalPad)
                Stepper("\(count) people",value:$count,in:2...30)
                if let sum = amountValue(split),sum > 0 {
                    let cents = Int((sum*100).rounded())
                    let base = cents/count
                    Text(cash(Double(base)/100)+" each")
                    if cents%count > 0 {Text("\(cents%count) people add one cent each.")}
                    if base >= 100 && !tag.isEmpty {Button("Request base share"){start(2);first = String(format:"%.2f",Double(base)/100)}}
                }
            }
            Section("Saved Cashtags"){
                TextField("$Cashtag",text:$person).textInputAutocapitalization(.never).autocorrectionDisabled()
                Button("Save contact"){
                    let t = person.hasPrefix("$") ? String(person.dropFirst()) : person
                    guard t.range(of:"^(?=.*[A-Za-z])[A-Za-z0-9]{1,20}$",options:.regularExpression) != nil,!contacts.contains(where:{$0.lowercased()==t.lowercased()}) else {feedback = "Check the tag or existing contacts";return}
                    people = (contacts+[t]).joined(separator:",");person = "";feedback = ""
                }
                if !feedback.isEmpty {Text(feedback)}
                TextField("Find a saved contact",text:$contactSearch)
                ForEach(contacts.filter{contactSearch.isEmpty || $0.localizedCaseInsensitiveContains(contactSearch.replacingOccurrences(of:"$",with:""))},id:\.self){t in Button("Pay $"+t){start(1);first = t}.swipeActions{Button("Remove",role:.destructive){people = contacts.filter{$0 != t}.joined(separator:",")}}}
            }
            if !tag.isEmpty {ShareLink(item:"https://cash.app/$"+tag){Text("Share my payment link")}}
        }.navigationTitle("People")}
    }
    var previewPanel:some View {
        Section("Preview"){
                skin.aspectRatio(CGFloat(1.636),contentMode:.fit).clipShape(RoundedRectangle(cornerRadius:16)).id(revision)
                Button { designing = true } label: {
                    HStack { Text("Choose design"); Spacer(); Text(names[slot]).foregroundStyle(.secondary); Image(systemName:"chevron.right") }
                }
            }
    }
    var toolsPanel:some View {
        Section("Tools"){
                NavigationLink("Reminders"){Reminders()}
                NavigationLink("Apple Wallet setup"){BMSetup()}
                Button("3D foil viewer"){previewMesh = true}
                Slider(value:$shine,in:0...1){Text("Foil strength")}
                Text("Foil strength · "+String(Int(shine*100))+"%")
            }.fullScreenCover(isPresented:$previewMesh){
                VStack{Button("Close"){previewMesh = false};Prism(artwork:UIImage(contentsOfFile:photoURL(slot).path) ?? UIImage(named:"bm_coast"+String(slot)) ?? UIImage(named:"coast"+String(slot)) ?? UIImage(),strength:shine);Text("Drag to rotate · Pinch to zoom")}.background(.black)
            }
    }
    var profilePanel:some View {
        Section("Profile"){
                TextField("Display name",text:$alias)
                TextField("Savings goal name",text:potBinding)
                TextField("Pronouns",text:$pronouns)
                TextField("Bio",text:$bio)
                Picker("Emblem",selection:$badge){ForEach(["✦","♛","♡","★","☾","⚡"],id:\.self){Text($0)}}
                Toggle("Savings achievements",isOn:$progression)
                HStack {
                    BMAvatar(index:portraitOne).frame(width:38,height:38)
                    Picker("My portrait",selection:$portraitOne){ ForEach(0..<6,id:\.self){ Text("Style \($0+1)").tag($0) } }
                }
                HStack {
                    BMAvatar(index:portraitTwo).frame(width:38,height:38)
                    Picker("Partner portrait",selection:$portraitTwo){ ForEach(0..<6,id:\.self){ Text("Style \($0+1)").tag($0) } }
                }
                TextField("Monthly budget (USD)",text:$budget).keyboardType(.decimalPad)
                if !budget.isEmpty && limit == 0 {Text("Use a positive amount to enable budgeting")}
            }
    }
    var artPanel:some View {
        Section("Card studio · "+names[slot]){
                Picker("Theme",selection:$theme){ForEach(themes.indices,id: \.self){i in Text(themes[i]).tag(i)}}
                Button("Surprise me"){slot = Int.random(in:0..<names.count);flipped = false;tab = 0}
                PhotosPicker("Choose card artwork",selection:$photo,matching:.images).disabled(busy).onChange(of:photo){ item in
                    guard let item else {return}
                    let index = slot
                    busy = true
                    Task { @MainActor in
                        defer { busy = false;photo = nil }
                        do {
                            guard let d = try await item.loadTransferable(type:Data.self),let im = UIImage(data:d),let thumb = await im.byPreparingThumbnail(ofSize:CGSize(width:1500,height:1500)),let jpg = thumb.jpegData(compressionQuality:0.88) else {throw CocoaError(.fileReadCorruptFile)}
                            try jpg.write(to:photoURL(index),options:[.atomic,.completeFileProtection]);revision += 1;feedback = "Artwork saved"
                        }catch{feedback = "Could not save this image"}
                    }
                }
                Button("Restore original artwork"){try? FileManager.default.removeItem(at:photoURL(slot));revision += 1}
                Toggle("Tilt with device",isOn:$gyro);Toggle("Haptics",isOn:$vibrate);Toggle("Card motion",isOn:$motion)
            }
    }
    var designCode:String { "BM1-\(slot)-\(theme)-\(Int((shine*100).rounded()))" }
    var presetsPanel:some View {
        Section("Community presets"){
                ShareLink(item:designCode){Text("Share design code")}
                Text("Codes include the built-in design, accent and foil setting only. Your photos and Cashtag stay private.")
                TextField("Paste BM1 code",text:$code).autocorrectionDisabled()
                Button("Import preset"){
                    let f = code.trimmingCharacters(in:.whitespacesAndNewlines).components(separatedBy:"-")
                    guard f.count == 4, f[0] == "BM1", let a = Int(f[1]),names.indices.contains(a),let b = Int(f[2]),themes.indices.contains(b),let c = Int(f[3]),(0...100).contains(c) else {feedback = "Invalid design code";return}
                    slot = a;theme = b;shine = Double(c)/100;code = "";flipped = false;tab = 0
                }
            }
    }
    var privacyPanel:some View {
        Section("Privacy"){
                Toggle("Hide totals",isOn:$hide)
                Toggle("Device authentication",isOn:Binding(get:{lock},set:{if $0 {verify(true)}else{lock = false}}))
                if !feedback.isEmpty {Text(feedback)}
            }
    }
    var creatorPanel:some View {
        Section("Buck Me 2.2.0"){
                Text("By Ksyusha (Ксюша) · Independent local tracker. No bank synchronization.")
                Link("Creator on GitHub",destination:URL(string:"https://github.com/y2kbeatzz-dot")!)
                Link("Portfolio",destination:URL(string:"https://y2kbeatzz-dot.github.io/Ksyusha-Portfolio/")!)
                Link("VelaVoice",destination:URL(string:"https://github.com/y2kbeatzz-dot/VelaVoice")!)
                Link("Nevermore",destination:URL(string:"https://github.com/y2kbeatzz-dot/Nevermore")!)
                Link("Report an issue",destination:URL(string:"https://github.com/y2kbeatzz-dot/Buck-me/issues")!)
                Link("Releases and updates",destination:URL(string:"https://github.com/y2kbeatzz-dot/Buck-me/releases")!)
            }
    }
    var settings:some View {
        NavigationStack {Form{
            previewPanel
            toolsPanel
            profilePanel
            artPanel
            presetsPanel
            privacyPanel
            creatorPanel
        }.navigationTitle("Studio")}
    }
    var body:some View {
        Group{
            if !ready && !storageIssue {ProgressView()} else if storageIssue {VStack{Text("Ledger unavailable. Unlock your device and retry. Existing records are preserved.");Button("Retry"){loadRecords()}}.padding()}
            else if lock && !unlocked {
                VStack {Text("Buck Me").font(.largeTitle.bold());Button("Unlock"){verify(false)};Text(feedback)}
            } else {
                TabView(selection:$tab){
                    dashboard.tabItem{Label("Wallet",systemImage:"creditcard.fill")}.tag(0)
                    activity.tabItem{Label("Activity",systemImage:"chart.bar.fill")}.tag(1)
                    friends.tabItem{Label("People",systemImage:"person.2.fill")}.tag(2)
                    settings.tabItem{Label("Studio",systemImage:"paintbrush.fill")}.tag(3)
                }.onChange(of:tab){_ in feedback = ""}.sheet(isPresented:$edit){form}
                    .sheet(isPresented:$designing) {
                        BMDesignPicker(names:names,initial:slot,motion:allowsMotion,accent:violet,photoURL:photoURL,onApply:selectDesign)
                    }
            }
        }.onAppear{if !ready {loadRecords()}}.onOpenURL{url in
            if url.scheme == "buckme" {tab = ["cards":0,"activity":1,"people":2][url.host ?? ""] ?? 0}
        }.overlay { if lock && phase != .active { Color.black.ignoresSafeArea() } }.preferredColorScheme(tab == 0 ? .light : .dark).tint(tab == 0 ? violet : lime).onChange(of:hide){h in if h {if #available(iOS 16.1,*) {Task{try? await LiveGoal.update(bucket,0,0,start:true);liveMessage = ""}}}}.onChange(of:phase){s in
            if s == .background {auth?.invalidate();auth = nil;unlocked = false;edit = false;inspect = false;designing = false}
        }
    }
    var form:some View {
        NavigationStack {
            Form {
                if !request.isEmpty && (mode == 1 || mode == 2) {
                    Section {
                        VStack(spacing:12) {
                            Image(systemName:mode == 1 ? "arrow.up.right.circle.fill" : "arrow.down.left.circle.fill")
                                .font(.system(size:46)).foregroundStyle(violet).accessibilityHidden(true)
                            Text(mode == 1 ? "Review payment" : "Review request").font(.title2.bold())
                            Text(request).font(.headline).multilineTextAlignment(.center).textSelection(.enabled)
                            Text(mode == 1 ? "Nothing has been sent. Verify the recipient and enter this amount in Cash App." : "Sharing this request does not move money.")
                                .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        }.frame(maxWidth:.infinity).padding(.vertical,18)
                    }
                    Section {
                        if mode == 1 {
                            Button("Continue to Cash App") {
                                let t = first.hasPrefix("$") ? String(first.dropFirst()) : first
                                if let u = URL(string:"https://cash.app/$"+t) { openURL(u) { ok in if !ok { error = "Could not open Cash App" } } }
                            }.font(.headline)
                        } else {
                            ShareLink(item:request) { Label("Share request",systemImage:"square.and.arrow.up") }
                        }
                        Button("Edit details") { withAnimation(allowsMotion ? .easeInOut(duration:0.2) : nil) { request = ""; error = "" } }
                        if !error.isEmpty { Text(error).foregroundStyle(.red) }
                    }
                } else {
                if mode == 3 {
                    Picker("Savings action",selection:$savingsMethod){
                        Text("Add").tag(0);Text("Withdraw").tag(1);Text("Set total").tag(2)
                    }.pickerStyle(.segmented).onChange(of:savingsMethod){ method in first = method == 2 ? String(saved) : "" }
                    TextField(savingsMethod == 2 ? "New total (USD)" : "Amount (USD)",text:$first).keyboardType(.decimalPad)
                } else {
                    TextField(["Your $Cashtag","Recipient $Cashtag","Amount in USD"][mode],text:$first).textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(mode == 2 ? .decimalPad : .asciiCapable)
                }
                if mode == 0 {
                    TextField("Card nickname",text:$second)
                    TextField("Optional last four only",text:$digits).keyboardType(.numberPad).onChange(of:digits){ v in digits = String(v.prefix(4)) }
                }
                if mode == 3 {
                    TextField(progression ? "First milestone (USD)" : "Goal (USD)",text:$second).keyboardType(.decimalPad)
                    Text("Current savings: "+masked(saved)).font(.caption)
                    if progression {
                        BMMilestoneRow(level:savingsLevel,accent:violet)
                        ForEach(milestones.indices,id:\.self){ i in
                            HStack{Image(systemName:i < savingsLevel ? "checkmark.seal.fill" : "lock.fill");Text(masked(milestones[i]));Spacer();Text(BMMascot.tierName(i+1)).font(.caption)}
                        }
                    }
                }
                if mode == 2 {TextField("Note or emoji",text:$message).onChange(of:message){_ in request = ""}}
                if mode == 1 {
                    TextField("Amount in USD",text:$second).keyboardType(.decimalPad).onChange(of:second){_ in request = ""}
                    Text("Enter the amount again and confirm the recipient in Cash App.")
                }
                if !error.isEmpty { Text(error).foregroundStyle(.red) }
                Button(["Save","Review payment","Prepare request","Save"][mode]) {
                    withAnimation(allowsMotion ? .easeInOut(duration:0.2) : nil) { submit() }
                }.font(.headline)
                }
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
                revision += 1;flipped = false
            } else {
                guard let n = amountValue(second),n >= 1 else {error = "Enter at least $1";return}
                error = "";request = cash(n)+" to $"+name;return
            }
        } else {
            func amount(_ s:String) -> Double? {
                let v = s.replacingOccurrences(of:",",with:".")
                return v.range(of:"^[0-9]{1,8}([.][0-9]{1,2})?$",options:.regularExpression) == nil ? nil : Double(v)
            }
            guard let n = amount(first) else {error = "Check amount";return}
            if mode == 2 {
                guard n >= 1 else {error = "Minimum $1";return}
                error = "";request = "Please send \(cash(n)) to $\(tag) via https://cash.app/$\(tag)"+(message.isEmpty ? "" : " • "+String(message.prefix(120)));return
            }
            guard let g = amount(second) else {error = "Check goal";return}
            let oldSaved = saved
            let oldPeak = peakSaved
            let oldLevel = savingsLevel
            let newSaved: Double
            if savingsMethod == 0 { newSaved = oldSaved + n }
            else if savingsMethod == 1 {
                guard n <= oldSaved else {error = "Amount exceeds savings";return}
                newSaved = oldSaved - n
            } else { newSaved = n }
            guard newSaved <= 99_999_999.99 else {error = "Savings limit exceeded";return}
            let rounded = (newSaved * 100).rounded() / 100
            UserDefaults.standard.set(rounded,forKey:key("saved"))
            UserDefaults.standard.set(g,forKey:key("goal"))
            UserDefaults.standard.set(max(oldPeak,rounded),forKey:key("peakSaved"))
            goalVersion += 1
            if rounded > oldSaved { react(progression && savingsLevel > oldLevel ? .milestone : .deposit) }
            else if rounded < oldSaved { react(.withdrawal) }
            if #available(iOS 16.1,*) {Task{try? await LiveGoal.update(bucket,rounded,targetGoal,start:false)}}
        }
        edit = false
    }
}


// Draft selection stays independent of the persisted card slot until Apply.
private struct BMDesignPicker: View {
    let names: [String]
    let initial: Int
    let motion: Bool
    let accent: Color
    let photoURL: (Int) -> URL
    let onApply: (Int) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var draft: Int
    init(names: [String], initial: Int, motion: Bool, accent: Color, photoURL: @escaping (Int) -> URL, onApply: @escaping (Int) -> Void) {
        self.names = names
        self.initial = initial
        self.motion = motion
        self.accent = accent
        self.photoURL = photoURL
        self.onApply = onApply
        _draft = State(initialValue: initial)
    }
    private func step(_ delta: Int) {
        let target = BMDesignInteraction.bounded(draft,delta:delta,count:names.count)
        withAnimation(motion ? .spring(response:0.32,dampingFraction:0.86) : nil) { draft = target }
    }
    private func artwork(_ index: Int) -> some View {
        BMFace(index:index,custom:photoURL(index))
            .aspectRatio(1.636,contentMode:.fit)
            .clipShape(RoundedRectangle(cornerRadius:22))
            .overlay(RoundedRectangle(cornerRadius:22).strokeBorder(.white.opacity(0.19),lineWidth:1))
            .shadow(color:.black.opacity(0.18),radius:9,y:5)
            .padding(12)
            .accessibilityHidden(true)
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing:20) {
                    if motion {
                        TabView(selection:$draft) {
                            ForEach(names.indices,id:\.self) { index in artwork(index).tag(index) }
                        }.tabViewStyle(.page(indexDisplayMode:.never))
                            .aspectRatio(1.5,contentMode:.fit)
                            .accessibilityLabel("Card artwork")
                    } else {
                        artwork(draft).gesture(DragGesture(minimumDistance:20).onEnded { gesture in
                            let delta = BMDesignInteraction.swipeDelta(x:Double(gesture.translation.width),y:Double(gesture.translation.height),predictedX:Double(gesture.predictedEndTranslation.width))
                            if delta != 0 { step(delta) }
                        })
                    }
                    HStack(spacing:12) {
                        Button { step(-1) } label: { Image(systemName:"chevron.left").frame(width:48,height:48).background(.thinMaterial,in:Circle()) }
                            .disabled(draft == 0).accessibilityLabel("Previous design")
                        VStack(spacing:5) {
                            Text(names[draft]).font(.title2.bold()).multilineTextAlignment(.center)
                            Text("\(draft+1) of \(names.count)").font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
                        }.frame(maxWidth:.infinity)
                            .accessibilityElement(children:.combine)
                        Button { step(1) } label: { Image(systemName:"chevron.right").frame(width:48,height:48).background(.thinMaterial,in:Circle()) }
                            .disabled(draft == names.count-1).accessibilityLabel("Next design")
                    }
                    ProgressView(value:Double(draft+1),total:Double(names.count)).tint(accent).accessibilityHidden(true)
                    Text(draft == initial ? "Current design" : "Preview — not saved yet").font(.footnote).foregroundStyle(.secondary)
                    Button {
                        onApply(draft)
                        dismiss()
                    } label: {
                        Text("Use this design").font(.headline).frame(maxWidth:.infinity,minHeight:52)
                            .foregroundStyle(Color.black).background(Color(red:0.92,green:1,blue:0.46),in:RoundedRectangle(cornerRadius:18))
                    }.buttonStyle(.plain)
                }.padding(20).frame(maxWidth:560).frame(maxWidth:.infinity)
            }
            .navigationTitle("Card designs").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement:.cancellationAction) { Button("Cancel") { dismiss() } } }
        }.presentationDragIndicator(.visible)
        .transaction { if !motion { $0.animation = nil; $0.disablesAnimations = true } }
    }
}

struct CardTurn: AnimatableModifier {
    var angle:Double
    let back:Bool
    var animatableData:Double {get{angle} set{angle = newValue}}
    func body(content:Content)->some View {
        content.opacity((angle >= 90) == back ? 1 : 0)
            .rotation3DEffect(.degrees(angle - (back ? 180 : 0)),axis:(0,1,0))
    }
}

struct Drift: ViewModifier {
    let active:Bool
    @State private var manager = CMMotionManager()
    @State private var roll = 0.0
    @State private var pitch = 0.0
    @Environment(\.scenePhase) var scene
    func track(){
        manager.stopDeviceMotionUpdates()
        roll = 0;pitch = 0
        guard active && scene == .active && manager.isDeviceMotionAvailable else{return}
        manager.deviceMotionUpdateInterval = 1.0/30
        manager.startDeviceMotionUpdates(to:.main){ sample,_ in
            guard let a = sample?.gravity else{return}
            roll = a.x*14;pitch = a.z*10
        }
    }
    func body(content:Content)->some View {
        content.overlay {
            LinearGradient(colors:[.clear,.white.opacity(0.18),.clear],startPoint:.topLeading,endPoint:.bottomTrailing)
                .offset(x:CGFloat(roll*14)).allowsHitTesting(false)
        }.clipShape(RoundedRectangle(cornerRadius:24))
        .rotation3DEffect(.degrees(roll),axis:(0,1,0))
        .rotation3DEffect(.degrees(pitch),axis:(1,0,0))
        .onAppear{track()}.onDisappear{manager.stopDeviceMotionUpdates()}
        .onChange(of:scene){_ in track()}.onChange(of:active){_ in track()}
    }
}

private struct BMSetup: View {
    @State private var attempted = false
    var body: some View {
        List {
            BMProfilePass()
            Section("Cash App Card") {
                Text("In Cash App, select your card and look for Add to Apple Pay. Purchases use your Cash App balance. Buck Me only tracks manual entries.")
                Link("Visit Cash App", destination: URL(string:"https://cash.app/")!)
            }
            Section("Add an eligible card") {
                if PKPassLibrary.isPassLibraryAvailable() && PKPaymentAuthorizationController.canMakePayments() {
                    Button(attempted ? "Retry Wallet setup" : "Open Apple Wallet setup") {
                        attempted = true
                        PKPassLibrary().openPaymentSetup()
                    }
                } else {
                    Text("Apple Pay setup is unavailable on this device. Check your device settings and card eligibility.")
                }
                if attempted {
                    Text("Check Wallet for your card. Buck Me cannot confirm whether it was added.")
                }
                Text("If setup doesn’t open, go to Wallet, tap +, choose Debit or Credit Card and complete issuer verification. Enter card details only in Wallet or Cash App.")
                Link("Troubleshoot with Apple",destination:URL(string:"https://support.apple.com/en-us/108398")!)
            }
        }.navigationTitle("Apple Wallet").tint(.indigo)
    }
}

private struct BMMark: View {
    var body: some View {
        Image(uiImage:bmSymbol).renderingMode(.template).resizable().scaledToFit()
    }
}

private let bmLogo = UIImage(data:Data(base64Encoded:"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")!)!
private let bmSymbol: UIImage = {
    guard let source = bmLogo.cgImage, let mark = source.cropping(to:CGRect(x:76,y:0,width:237,height:258)) else { return bmLogo }
    return UIImage(cgImage:mark)
}()

private struct BMRoot: View {
    @State private var splash = true
    var body: some View {
        Wallet().overlay {
            if splash {
                ZStack {
                    LinearGradient(colors:[.indigo,Color(red:0.5,green:0.1,blue:0.92),.indigo],startPoint:.topLeading,endPoint:.bottomTrailing).ignoresSafeArea()
                    VStack(spacing:12) {
                        Image(uiImage:bmLogo).renderingMode(.template).resizable().scaledToFit().frame(width:240).accessibilityLabel("Buck Me")
                        EmptyView()
                    }.foregroundStyle(.white)
                }.task {
                    try? await Task.sleep(nanoseconds:950_000_000)
                    withAnimation(.easeOut(duration:0.25)) { splash = false }
                }
            }
        }
    }
}

private struct BMFace: View {
    let index: Int
    var custom: URL? = nil
    var body: some View {
        ZStack {
            LinearGradient(colors:[Color(red:0.28,green:0.02,blue:0.78),Color(red:0.62,green:0,blue:0.95),Color(red:0.9,green:0.04,blue:0.72)],startPoint:.top,endPoint:.bottom)
            if let url = custom, let photo = UIImage(contentsOfFile:url.path) {
                Color.clear.overlay(Image(uiImage:photo).resizable().scaledToFill()).clipped()
            } else if index != 0, let art = UIImage(named:"bm_coast"+String(index)) ?? UIImage(named:"coast"+String(index)) {
                Image(uiImage:art).resizable().overlay(Color.black.opacity(0.22))
            } else {
                GeometryReader { geo in
                    BMMark().foregroundStyle(.pink.opacity(0.5)).frame(width:geo.size.width*0.52,height:geo.size.height*1.1).offset(x:geo.size.width*0.06,y:geo.size.height*0.06)
                }
            }
        }.clipped()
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

private struct BMAvatar: View {
    let index: Int
    var i: Int { max(0,min(5,index)) }
    var hair: Color { [Color(red:0.15,green:0.11,blue:0.21),.brown,.black,.purple,.orange,.gray][i] }
    var skin: Color { [Color(red:0.82,green:0.58,blue:0.41),Color(red:0.95,green:0.74,blue:0.60),Color(red:0.51,green:0.32,blue:0.23),Color(red:0.98,green:0.82,blue:0.70),Color(red:0.87,green:0.66,blue:0.47),Color(red:0.69,green:0.44,blue:0.30)][i] }
    var backdrop: Color { [Color.teal,.pink,.indigo,.mint,.orange,.blue][i] }
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack {
                Circle().fill(backdrop.gradient)
                Capsule().fill(Color.indigo).frame(width:w*0.72,height:w*0.44).offset(y:w*0.35)
                RoundedRectangle(cornerRadius:w*0.24).fill(hair).frame(width:w*0.72,height:w*0.76).offset(y:-w*0.08)
                RoundedRectangle(cornerRadius:w*0.21).fill(skin).frame(width:w*0.49,height:w*0.54).offset(y:-w*0.02)
                Capsule().fill(hair).frame(width:w*0.48,height:w*0.18).rotationEffect(.degrees(i % 2 == 0 ? -15 : 20)).offset(y:-w*0.25)
                HStack(spacing:w*0.13){ Circle().fill(Color.black.opacity(0.8)).frame(width:w*0.05);Circle().fill(Color.black.opacity(0.8)).frame(width:w*0.05) }.offset(y:-w*0.05)
                Capsule().fill(Color.pink.opacity(0.7)).frame(width:w*0.10,height:w*0.035).offset(y:w*0.13)
                if i == 2 || i == 5 {
                    HStack(spacing:w*0.02){Circle().strokeBorder(.black,lineWidth:w*0.025);Circle().strokeBorder(.black,lineWidth:w*0.025)}
                        .frame(width:w*0.38,height:w*0.14).offset(y:-w*0.05)
                }
            }
        }.clipShape(Circle())
    }
}

private struct BMProfilePass: View {
    @AppStorage("tag") private var tag = ""
    @State private var choosing = false
    @State private var addition: BMAddition?
    @State private var notice = ""
    var body: some View {
        Section("Buck Me QR pass") {
            Text("Show your Cash App profile QR in Wallet. Anyone who scans it can see your public Cashtag. This pass cannot hold money or pay by tap.")
            if tag.isEmpty {
                Text("Use Edit card to save your public Cashtag first.")
            } else {
                Text("Profile · $"+tag)
                Button("Import signed Buck Me pass") { choosing = true }
                Text("Select your signed BuckMe.pkpass in Files. Check the Cashtag and QR before tapping Add.").font(.footnote)
            }
            if !notice.isEmpty { Text(notice).font(.callout) }
        }
        .fileImporter(isPresented:$choosing,allowedContentTypes:[UTType(filenameExtension:"pkpass") ?? .data]) { result in
            do {
                let url = try result.get()
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                guard url.pathExtension.lowercased() == "pkpass",
                      let size = try url.resourceValues(forKeys:[.fileSizeKey]).fileSize,
                      size > 0 && size <= 2000000 else {
                    notice = "Choose a BuckMe.pkpass under 2 MB."
                    return
                }
                let pass = try PKPass(data:Data(contentsOf:url))
                guard pass.passType == .barcode, pass.organizationName == "Buck Me",
                      (pass.localizedValue(forFieldKey:"profile") as? String) == "$"+tag else {
                    notice = "This pass doesn’t match your Buck Me profile."
                    return
                }
                guard PKAddPassesViewController.canAddPasses(),
                      let controller = PKAddPassesViewController(pass:pass) else {
                    notice = "Wallet can’t add this pass on this device."
                    return
                }
                notice = ""
                addition = BMAddition(controller:controller)
            } catch {
                notice = "Couldn’t read or verify this pass. Choose a valid Apple-signed pass file."
            }
        }
        .sheet(item:$addition,onDismiss:{notice = "Check Wallet to see whether the pass was added."}) { item in
            BMAddSheet(controller:item.controller)
        }
    }
}
private struct BMAddition: Identifiable {
    let id = UUID()
    let controller: PKAddPassesViewController
}
private struct BMAddSheet: UIViewControllerRepresentable {
    let controller: PKAddPassesViewController
    @Environment(\.dismiss) var dismiss
    final class Coordinator: NSObject, PKAddPassesViewControllerDelegate {
        let close: DismissAction
        init(_ close: DismissAction) { self.close = close }
        func addPassesViewControllerDidFinish(_ controller: PKAddPassesViewController) { close() }
    }
    func makeCoordinator() -> Coordinator { Coordinator(dismiss) }
    func makeUIViewController(context: Context) -> PKAddPassesViewController {
        controller.delegate = context.coordinator
        return controller
    }
    func updateUIViewController(_ controller: PKAddPassesViewController, context: Context) {}
}
