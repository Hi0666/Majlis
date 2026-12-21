import SwiftUI
import WebKit

let siteURL = URL(string: "https://hi0666.github.io/Majlis/")!

@main
struct MajalisApp: App {
    var body: some Scene {
        WindowGroup {
            SiteView()
                .ignoresSafeArea(.container, edges: .bottom)
                .background(Color(red: 62/255, green: 106/255, blue: 128/255).ignoresSafeArea())
        }
    }
}

struct SiteView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let cfg = WKWebViewConfiguration()
        cfg.allowsInlineMediaPlayback = true
        let web = WKWebView(frame: .zero, configuration: cfg)
        web.navigationDelegate = context.coordinator
        web.uiDelegate = context.coordinator
        web.allowsBackForwardNavigationGestures = true
        let rc = UIRefreshControl()
        rc.addTarget(context.coordinator, action: #selector(Coordinator.reload(_:)), for: .valueChanged)
        web.scrollView.refreshControl = rc
        context.coordinator.web = web
        web.load(URLRequest(url: siteURL))
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        weak var web: WKWebView?

        @objc func reload(_ rc: UIRefreshControl) {
            web?.reload()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { rc.endRefreshing() }
        }

        // the site stays inside; maps, YouTube, WhatsApp etc. open in their own apps
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = action.request.url else { return decisionHandler(.allow) }
            let inside = url.host == siteURL.host || url.scheme == "about" || url.scheme == "blob" || url.scheme == "data"
            if inside || action.targetFrame?.isMainFrame == false {
                decisionHandler(.allow)
            } else {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
            }
        }

        // target=_blank links
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if let url = action.request.url { UIApplication.shared.open(url) }
            return nil
        }
    }
}
