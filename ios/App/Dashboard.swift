import SwiftUI
import WebKit

struct Dashboard: View {
    @State private var failed = false
    @State private var showQuakes = false
    @State private var attempt = 0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if failed {
                ContentUnavailableView {
                    Label("OSIRIS에 연결할 수 없습니다", systemImage: "globe")
                } description: {
                    Text("인터넷 연결을 확인한 후 다시 시도하세요.")
                } actions: {
                    Button("다시 시도") {
                        attempt += 1
                        failed = false
                    }.buttonStyle(.borderedProminent)
                    Button("USGS 지진 지도 열기") { showQuakes = true }
                }
            } else {
                DashboardWebView(failed: $failed).id(attempt)
            }
        }
        .sheet(isPresented: $showQuakes) {
            Earthquakes().presentationDragIndicator(.visible)
        }
    }
}

private struct DashboardWebView: UIViewRepresentable {
    @Binding var failed: Bool
    static let home = URL(string: "https://osirisai.live/")!

    func makeCoordinator() -> Coordinator { Coordinator(failed: $failed) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = [.audio]
        config.preferences.isElementFullscreenEnabled = true
        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = .black
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.bounces = false
        web.allowsBackForwardNavigationGestures = true
        web.navigationDelegate = context.coordinator
        web.uiDelegate = context.coordinator
        web.load(URLRequest(url: Self.home, timeoutInterval: 35))
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {}

    @MainActor final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        @Binding var failed: Bool

        init(failed: Binding<Bool>) { _failed = failed }

        func webView(_ web: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = action.request.url else { return decisionHandler(.cancel) }
            if action.targetFrame?.isMainFrame == false {
                return decisionHandler(.allow)
            }
            let local = url.scheme == "https" && url.host == DashboardWebView.home.host
            if local && action.targetFrame != nil { return decisionHandler(.allow) }
            decisionHandler(.cancel)
            if ["https", "http", "mailto", "tel"].contains(url.scheme ?? ""),
               action.navigationType == .linkActivated || action.targetFrame == nil {
                UIApplication.shared.open(url)
            } else if web.url == nil {
                failed = true
            }
        }

        func webView(_ web: WKWebView, decidePolicyFor response: WKNavigationResponse,
                     decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            if response.isForMainFrame, let http = response.response as? HTTPURLResponse,
               http.statusCode >= 400 {
                decisionHandler(.cancel)
                failed = true
            } else {
                decisionHandler(.allow)
            }
        }

        func webView(_ web: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!,
                     withError error: Error) {
            if (error as NSError).code != NSURLErrorCancelled { failed = true }
        }

        func webView(_ web: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            if (error as NSError).code != NSURLErrorCancelled { failed = true }
        }

        func webViewWebContentProcessDidTerminate(_ web: WKWebView) {
            failed = true
        }
    }
}
