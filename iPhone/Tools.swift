import SwiftUI
import Vision
import PhotosUI
import CryptoKit
import Security
import ActivityKit
import UserNotifications
import PassKit
import SceneKit

enum Vault {
    static func key(create:Bool)throws->SymmetricKey {
        let base:[String:Any] = [kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"BuckMe.local",kSecAttrAccount as String:"ledger.v1"]
        var query = base
        query[kSecReturnData as String] = true
        var item:CFTypeRef?
        let result = SecItemCopyMatching(query as CFDictionary,&item)
        if result == errSecSuccess,let data = item as? Data,data.count == 32 {return SymmetricKey(data:data)}
        guard create,result == errSecItemNotFound else {throw CocoaError(.fileReadNoPermission)}
        let key = SymmetricKey(size:.bits256)
        var add = base
        add[kSecValueData as String] = key.withUnsafeBytes{Data($0)}
        add[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        guard SecItemAdd(add as CFDictionary,nil) == errSecSuccess else {throw CocoaError(.fileWriteNoPermission)}
        return key
    }
    static func encrypt(_ d:Data)throws->Data {
        guard let c = try AES.GCM.seal(d,using:key(create:true)).combined else {throw CocoaError(.fileWriteUnknown)}
        return c
    }
    static func decrypt(_ d:Data)throws->Data {
        try AES.GCM.open(AES.GCM.SealedBox(combined:d),using:key(create:false))
    }
}

struct PaymentSetup:View {
    var body:some View {
        Form {
            Section("Pay in stores"){
                Text("Use an eligible Cash App Card in Apple Wallet. Add the real card and verify it with the issuer. Card artwork here is decorative.")
                Button("Set up Apple Pay"){PKPassLibrary().openPaymentSetup()}.disabled(!PKPaymentAuthorizationController.canMakePayments())
                Text("At checkout, double-click the side button on a Face ID iPhone, select your Cash App Card, authenticate and hold the top near the reader.")
                Link("Cash App Card guide",destination:URL(string:"https://cash.app/learn/getting-started/what-is-a-cash-app-card")!)
            }
        }.navigationTitle("Tap to pay")
    }
}

struct Reminders:View {
    @State var time = Date().addingTimeInterval(3600)
    @State var kind = "Savings"
    @State var daily = false
    @State var message = ""
    @State var scheduled:[String] = []
    let center = UNUserNotificationCenter.current()
    func refresh() async {
        scheduled = await center.pendingNotificationRequests().map{$0.identifier}.filter{$0.hasPrefix("bm.")}.sorted()
    }
    var body:some View {
        Form{
            Picker("Reminder",selection:$kind){ForEach(["Savings","Bills","Payday","Subscription","Budget"],id:\.self){Text($0)}}
            Toggle("Daily",isOn:$daily)
            DatePicker("When",selection:$time,displayedComponents:daily ? [.hourAndMinute] : [.date,.hourAndMinute])
            Button("Save reminder"){
                Task {
                    do {
                        guard try await center.requestAuthorization(options:[.alert,.sound]) else {message = "Allow notifications in Settings.";return}
                        let fields:Set<Calendar.Component> = daily ? [.hour,.minute] : [.year,.month,.day,.hour,.minute]
                        let parts = Calendar.current.dateComponents(fields,from:time)
                        let trigger = UNCalendarNotificationTrigger(dateMatching:parts,repeats:daily)
                        guard trigger.nextTriggerDate() != nil else {message = "Choose a future time.";return}
                        let content = UNMutableNotificationContent()
                        content.title = "Buck Me";content.body = "Time to review your "+kind.lowercased()+".";content.sound = .default
                        try await center.add(UNNotificationRequest(identifier:"bm."+kind,content:content,trigger:trigger))
                        message = "Scheduled";await refresh()
                    }catch{message = error.localizedDescription}
                }
            }
            Text("One alert per type. Saving replaces the previous time. "+message)
            ForEach(scheduled,id:\.self){id in Button("Cancel "+String(id.dropFirst(3)),role:.destructive){center.removePendingNotificationRequests(withIdentifiers:[id]);scheduled.removeAll{$0 == id}}}
        }.navigationTitle("Reminders").task{await refresh()}
    }
}

@available(iOS 16.1, *)
enum LiveGoal {
    static func update(_ index:Int,_ saved:Double,_ target:Double,start:Bool) async throws {
        let state = GoalStatus.ContentState(percent:Int(min(100,max(0,saved/max(0.01,target)*100))))
        for a in Activity<GoalStatus>.activities {
            if start || (a.attributes.index == index && target <= 0) {await a.end(using:nil,dismissalPolicy:.immediate)}
            else if a.attributes.index == index {await a.update(using:state)}
        }
        if start && target > 0 {
            _ = try Activity.request(attributes:GoalStatus(index:index),contentState:state,pushType:nil)
        }
    }
}

struct ReadReceipt:View {
    @Binding var amount:String
    @Binding var note:String
    @State var photo:PhotosPickerItem?
    @State var status = ""
    @State var busy = false
    var body:some View {
        PhotosPicker("Scan receipt from photos",selection:$photo,matching:.images).disabled(busy)
            .onChange(of:photo){item in
                guard let item else{return}
                busy = true;status = "Reading image…"
                Task {
                    defer{busy = false;photo = nil}
                    do{
                        guard let data = try await item.loadTransferable(type:Data.self) else {throw CocoaError(.fileReadUnknown)}
                        let lines = try await Task.detached(priority:.userInitiated){ () throws -> [String] in
                            let req = VNRecognizeTextRequest()
                            req.recognitionLevel = .accurate
                            try VNImageRequestHandler(data:data,options:[:]).perform([req])
                            return (req.results ?? []).compactMap{$0.topCandidates(1).first?.string}
                        }.value
                        if note.isEmpty {note = String((lines.first ?? "").prefix(70))}
                        let text = lines.joined(separator:" ")
                        if let range = text.range(of:#"(?i)\b(total|amount due|balance due)\b[^0-9]{0,16}[0-9,]+\.[0-9]{2}"#,options:.regularExpression){
                            amount = text[range].filter{$0.isNumber || $0 == "."}
                            status = "Check the amount and merchant before saving."
                        }else{status = "No clear total. Enter the amount manually."}
                    }catch{status = "Could not read this photo."}
                }
            }
        if !status.isEmpty {Text(status).font(.caption)}
    }
}

struct Prism: UIViewRepresentable {
    let artwork:UIImage
    let strength:Double
    func makeUIView(context:Context)->SCNView{
        let v = SCNView()
        v.backgroundColor = .black
        let scene = SCNScene()
        v.scene = scene
        let camera = SCNNode()
        camera.camera = SCNCamera()
        camera.camera?.projectionDirection = .horizontal
        camera.camera?.fieldOfView = 52
        camera.position = SCNVector3(0,0,4.4)
        scene.rootNode.addChildNode(camera);v.pointOfView = camera
        let box = SCNBox(width:3.4,height:2.08,length:0.048,chamferRadius:0.023)
        box.chamferSegmentCount = 8
        let foil = SCNMaterial()
        foil.lightingModel = .constant
        foil.diffuse.contents = artwork
        foil.setValue(NSNumber(value:strength),forKey:"shine")
        foil.shaderModifiers = [.fragment:"""
        #pragma arguments
        float shine;
        #pragma body
        float2 uv = _surface.diffuseTexcoord;
        float phase = uv.x + 0.38 * uv.y + _surface.normal.x * 0.9 + _surface.normal.y * 0.45;
        float3 hue = 0.5 + 0.5 * cos(phase * 12.0 + float3(0.0,2.09,4.19));
        float band = pow(max(0.0,cos(phase * 5.8)),12.0);
        _output.color.rgb += hue * band * shine * 0.64;
        """]
        let rim = SCNMaterial()
        rim.lightingModel = .constant;rim.diffuse.contents = UIColor.lightGray
        box.materials = [foil,rim,foil,rim,rim,rim]
        let card = SCNNode(geometry:box)
        card.eulerAngles = SCNVector3(0.13,-0.25,0)
        scene.rootNode.addChildNode(card)
        v.allowsCameraControl = true
        v.defaultCameraController.target = SCNVector3Zero
        return v
    }
    func updateUIView(_ uiView:SCNView,context:Context){}
}
