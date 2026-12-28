import SwiftUI
import WebKit

/// Offline fictional wallet. No provider credentials, ledger references, or external navigation.
struct WorldWalletScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var systemReduce
    @AppStorage("motion") private var motion = true
    @AppStorage("motionIntensity") private var intensity = 1
    @AppStorage("world.wallet.live.v1") private var live = false
    @State private var liveError = ""
    @State private var showError = false
    private var reduce: Bool { systemReduce || !motion || intensity <= 0 || ProcessInfo.processInfo.isLowPowerModeEnabled }

    var body: some View {
        NavigationStack {
            Group {
                if let url = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "WorldWallet") {
                    OfflineWorldWallet(url: url, reduceMotion: reduce)
                } else {
                    Text("The offline game resource is unavailable. Install a complete Buck Me build.").padding()
                }
            }
            .navigationTitle("Seabright Wallet")
            .navigationBarTitleDisplayMode(.inline)
             .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
                if #available(iOS 16.2, *) {
                    ToolbarItem(placement: .primaryAction) {
                        Menu(live ? "Live on" : "Live") {
                            Button("Start / refresh fictional goal") {
                                Task { @MainActor in
                                    do { try await SeabrightLive.publish(start: true); live = true }
                                    catch { liveError = error.localizedDescription; showError = true }
                                }
                            }
                            Button("Stop Live Activity") {
                                live = false; Task { await SeabrightLive.stop() }
                            }
                        }
                    }
                }
            }
            .alert("Live Activity unavailable", isPresented: $showError) { Button("OK") {} } message: { Text(liveError) }
        }
        .preferredColorScheme(.light)
    }
}

private struct OfflineWorldWallet: UIViewRepresentable {
    let url: URL
    let reduceMotion: Bool
    private static let storeKey = "world.wallet.native.v1"
    func makeCoordinator() -> Coordinator { Coordinator(url: url) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let controller = config.userContentController
        let prior = UserDefaults.standard.string(forKey: Self.storeKey) ?? ""
        let literal = (try? JSONSerialization.data(withJSONObject: prior, options: [.fragmentsAllowed]))
            .flatMap { String(data: $0, encoding: .utf8) } ?? "\"\""
        let script = """
        window.BuckNative = {
          initial: \(literal),
          reduceMotion: \(reduceMotion ? "true" : "false"),
          save: function(text) { window.webkit.messageHandlers.buckWalletSave.postMessage(text); }
        };
        """
        controller.addUserScript(WKUserScript(source: script, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        controller.add(context.coordinator, name: "buckWalletSave")
        let web = WKWebView(frame: .zero, configuration: config)
        web.navigationDelegate = context.coordinator
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 0.96, green: 0.94, blue: 0.99, alpha: 1)
        web.scrollView.backgroundColor = web.backgroundColor
        web.allowsBackForwardNavigationGestures = false
        web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {}
    static func dismantleUIView(_ web: WKWebView, coordinator: Coordinator) {
        web.stopLoading()
        web.navigationDelegate = nil
        web.configuration.userContentController.removeScriptMessageHandler(forName: "buckWalletSave")
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        let url: URL
        init(url: URL) { self.url = url }
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            let allowed = navigationAction.request.url?.standardizedFileURL == url.standardizedFileURL
                && navigationAction.targetFrame?.isMainFrame == true
            decisionHandler(allowed ? .allow : .cancel)
        }
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard message.name == "buckWalletSave", message.frameInfo.isMainFrame,
                  message.webView?.url?.standardizedFileURL == url.standardizedFileURL,
                  let text = message.body as? String, text.utf8.count <= 131_072,
                  let data = text.data(using: .utf8),
                  let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
                  (obj["v"] as? Int) == 1 else { return }
            UserDefaults.standard.set(text, forKey: OfflineWorldWallet.storeKey)
            if #available(iOS 16.2, *), UserDefaults.standard.bool(forKey: "world.wallet.live.v1") {
                Task { @MainActor in
                    if UserDefaults.standard.bool(forKey: "world.wallet.live.v1") { try? await SeabrightLive.publish(start: false) }
                }
            }
        }
    }
}
