import SwiftUI
import PassKit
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
    let buckets = ["Family savings","Vacation","Emergency fund","Gaming setup","Christmas","Car"]
    func key(_ field:String)->String { bucket == 0 ? field : field + String(bucket) }
    var saved:Double { UserDefaults.standard.double(forKey:key("saved")) }
    var goal:Double { UserDefaults.standard.double(forKey:key("goal")) }
    var pot:String {UserDefaults.standard.string(forKey:key("pot")) ?? buckets[bucket]}
    var potBinding:Binding<String> {Binding(get:{pot},set:{UserDefaults.standard.set($0,forKey:key("pot"));goalVersion += 1})}
    var savedTotal:Double { (0...5).reduce(0.0){$0 + UserDefaults.standard.double(forKey:$1 == 0 ? "saved" : "saved"+String($1))} }
    var xp:Int { (tag.isEmpty ? 0:10) + (limit > 0 ? 10:0) + (rows.isEmpty ? 0:10) + (goal > 0 ? 10:0) + (goal > 0 && saved >= goal ? 60:0) }

    @AppStorage("slot") var slot = 0
    @State var flipped = false
    @State var offset = CGSize.zero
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
        Color.clear.aspectRatio(inspect ? 1080.0/660 : 2.05,contentMode:.fit).overlay {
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
        .rotation3DEffect(.degrees(motion ? min(18,max(-18,Double(offset.width)/6)) : 0),axis:(0,1,0))
        .rotation3DEffect(.degrees(motion ? min(16,max(-16,-Double(offset.height)/7)) : 0),axis:(1,0,0))
        .onTapGesture { flip() }
        .simultaneousGesture(DragGesture(minimumDistance:10).onChanged { offset = $0.translation }.onEnded { e in withAnimation(.spring()){offset = .zero;if abs(e.translation.width)>85 {slot = (slot + (e.translation.width < 0 ? 1 : 19)) % 20;flipped = false}} })
    }
    func flip(){ if tag.isEmpty { start(0) } else { if vibrate { UIImpactFeedbackGenerator(style:.light).impactOccurred() };withAnimation(motion ? .easeInOut(duration:0.3) : nil){flipped.toggle()} } }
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
                    BMMascot().frame(maxWidth:.infinity).frame(height:140).background(Color(red:0.97,green:0.92,blue:0.96),in:RoundedRectangle(cornerRadius:14))
                    Text(masked(saved)).font(.title.bold()).foregroundStyle(violet)
                    ProgressView(value:goal > 0 ? min(1,saved/goal) : 0).tint(violet).padding(.horizontal,40)
                    Text(goal <= 0 ? "Set your first goal" : "Goal "+masked(goal)).font(.subheadline)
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
    var dashboard: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:12){
                HStack {
                    BMMark().frame(width:29,height:32).accessibilityLabel("Buck Me").onTapGesture{taps += 1;if taps == 7 {slot = 19;taps = 0;flipped = false}}
                    Spacer()
                    Button{hide.toggle()}label:{Image(systemName:hide ? "eye.slash":"eye").frame(width:44,height:44)}.accessibilityLabel(hide ? "Reveal amounts":"Hide amounts")
                    Button{start(0)}label:{Label(tag.isEmpty ? "Set up" : "$"+tag,systemImage:"person.crop.circle.fill").lineLimit(1).font(.headline)}
                }.foregroundStyle(violet)
                card.id(revision).modifier(Drift(active:gyro && motion && !flipped && !inspect))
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
                savingsTile
                DisclosureGroup("✦    Perks",isExpanded:$perks){
                    Text(progression ? "★  "+String(xp)+" XP · "+(xp >= 100 ? "Goal champion" : "Saver") : "Progression is off")
                    Button("Browse designs"){tab = 3}.padding(8)
                }.padding(14).background(.white,in:RoundedRectangle(cornerRadius:13)).foregroundStyle(panel).tint(violet)
                HStack {action("↗ Pay",lime){start(1)};action("↙ Request",violet){start(tag.isEmpty ? 0 : 2)}}
                action("Apple Wallet setup",panel){paySetup = true}
                    .sheet(isPresented:$paySetup){NavigationStack{BMSetup().toolbar{Button("Close"){paySetup = false}}}}
                action(flipped ? "Show front" : "Show my QR",panel){flip()}
                VStack(alignment:.leading,spacing:14){
                action("Edit card",panel){start(0)}
                Text([badge,alias,pronouns,tag.isEmpty ? "Set up your $Cashtag" : "$"+tag].filter{!$0.isEmpty}.joined(separator:"   ·   ")).foregroundStyle(.secondary)
                if !bio.isEmpty {Text(bio).font(.caption).lineLimit(3)}
                ScrollView(.horizontal,showsIndicators:false){
                    HStack {ForEach(names.indices,id:\.self){i in
                        Button {slot = i;flipped = false;if vibrate {UISelectionFeedbackGenerator().selectionChanged()}} label:{
                            VStack{BMFace(index:i,custom:photoURL(i)).frame(width:79,height:47).clipShape(RoundedRectangle(cornerRadius:10));Text(names[i]).font(.caption.bold())}
                            .padding(5).background(i == slot ? violet : panel,in:RoundedRectangle(cornerRadius:14)).foregroundStyle(.white)
                        }
                    }}
                }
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
                Text(masked(saved)+"  /  "+(goal > 0 ? masked(goal) : "Set a goal")).bold().foregroundStyle(lime)
                ProgressView(value:goal > 0 ? min(1,saved/goal) : 0).tint(lime)
                if goal > 0 && saved >= goal {Label("Goal reached",systemImage:"star.fill").foregroundStyle(lime)}
                action("Update savings",panel){start(3)}
                if #available(iOS 16.1,*) {
                    HStack{
                        Button("Show % live"){
                            Task{do{try await LiveGoal.update(bucket,saved,goal,start:true);liveMessage = "Progress visible on Lock Screen"}catch{liveMessage = "Live Activities unavailable"}}
                        }.disabled(goal <= 0 || hide)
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
                        guard write([updated]+rows.filter{$0.id != editingID}) else{return}
                        editingID = nil
                        note = "";entry = "";query = "";scope = 0;feedback = "Entry saved"
                    }
                    if editingID != nil {Button("Cancel edit"){editingID = nil;entry = "";note = ""}}
                    if !feedback.isEmpty {Text(feedback)}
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
                Picker("Design",selection:$slot){ForEach(names.indices,id: \.self){i in Text(names[i]).tag(i)}}.onChange(of:slot){_ in flipped = false}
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
        Section("Buck Me 2.1.0"){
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
            }
        }.onAppear{if !ready {loadRecords()}}.onOpenURL{url in
            if url.scheme == "buckme" {tab = ["cards":0,"activity":1,"people":2][url.host ?? ""] ?? 0}
        }.overlay { if lock && phase != .active { Color.black.ignoresSafeArea() } }.preferredColorScheme(tab == 0 ? .light : .dark).tint(tab == 0 ? violet : lime).onChange(of:hide){h in if h {if #available(iOS 16.1,*) {Task{try? await LiveGoal.update(bucket,0,0,start:true);liveMessage = ""}}}}.onChange(of:phase){s in
            if s == .background {auth?.invalidate();auth = nil;unlocked = false;edit = false;inspect = false}
        }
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
                if mode == 2 {TextField("Note or emoji",text:$message).onChange(of:message){_ in request = ""}}
                if mode == 1 {
                    TextField("Amount in USD",text:$second).keyboardType(.decimalPad).onChange(of:second){_ in request = ""}
                    Text("Enter the amount again and confirm the recipient in Cash App.")
                }
                if !error.isEmpty { Text(error).foregroundStyle(.red) }
                if request.isEmpty { Button(["Save","Review payment","Prepare request","Save"][mode]){submit()} }
                else if mode == 1 {
                    Text(request).bold()
                    Button("Continue to Cash App"){
                        let t = first.hasPrefix("$") ? String(first.dropFirst()) : first
                        if let u = URL(string:"https://cash.app/$"+t){openURL(u){ok in if !ok {error = "Could not open Cash App"}}}
                    }
                }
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
            UserDefaults.standard.set(n,forKey:key("saved"))
            UserDefaults.standard.set(g,forKey:key("goal"))
            goalVersion += 1
            if #available(iOS 16.1,*) {Task{try? await LiveGoal.update(bucket,n,g,start:false)}}
        }
        edit = false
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
        Canvas { context, size in
            context.scaleBy(x:size.width/100,y:size.height/110)
            var p = Path()
            p.addEllipse(in:CGRect(x:22,y:33,width:68,height:67))
            p.move(to:CGPoint(x:23,y:66))
            p.addLine(to:CGPoint(x:34,y:10))
            context.stroke(p,with:.foreground,style:StrokeStyle(lineWidth:19,lineCap:.round))
            for (x,y,w) in [(9,5,26),(11,36,23),(4,70,22),(72,60,19),(19,105,37)] {
                context.fill(Path(roundedRect:CGRect(x:CGFloat(x),y:CGFloat(y)-4,width:CGFloat(w),height:8),cornerRadius:4),with:.foreground)
            }
        }
    }
}

private struct BMRoot: View {
    @State private var splash = true
    var body: some View {
        Wallet().overlay {
            if splash {
                ZStack {
                    LinearGradient(colors:[.indigo,Color(red:0.5,green:0.1,blue:0.92),.indigo],startPoint:.topLeading,endPoint:.bottomTrailing).ignoresSafeArea()
                    VStack(spacing:12) {
                        BMMark().frame(width:132,height:145)
                        Text("buckme").font(.system(size:54,weight:.semibold,design:.rounded))
                    }.foregroundStyle(.white)
                }.task {
                    try? await Task.sleep(nanoseconds:750_000_000)
                    splash = false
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

private struct BMMascot: View {
    var body: some View {
        ZStack {
            Ellipse().fill(.purple.opacity(0.15)).frame(width:88,height:9).offset(y:44)
            Text("b").font(.system(size:118,weight:.black,design:.rounded)).foregroundStyle(Color(red:0.82,green:0.67,blue:0.99)).shadow(color:.indigo,radius:0,x:-6,y:1).offset(y:-6)
            Circle().fill(Color(red:0.82,green:0.67,blue:0.99)).frame(width:49,height:49).offset(x:8,y:13)
            Image(systemName:"face.smiling").font(.system(size:38)).foregroundStyle(.indigo).offset(x:8,y:13)
            Image(systemName:"dollarsign.circle.fill").foregroundStyle(.orange).offset(x:34,y:39)
        }.accessibilityHidden(true)
    }
}
