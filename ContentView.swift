import SwiftUI
import WebKit

struct ContentView: View {
    @State private var isLoading = true
    @State private var loadError = false
    @State private var webView: WKWebView?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let webView {
                WebViewContainer(webView: webView)
                    .ignoresSafeArea()
            }

            if isLoading {
                VStack(spacing: 12) {
                    ProgressView().tint(.white)
                    Text("جاري تحميل ماجد سبورت…")
                        .foregroundStyle(.white)
                        .font(.callout)
                }
                .padding(20)
                .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 16))
            }

            if loadError {
                VStack(spacing: 14) {
                    Text("تعذر تحميل الموقع")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Button("إعادة المحاولة") { webView?.reload() }
                        .buttonStyle(.borderedProminent)
                }
                .padding(24)
                .background(.black.opacity(0.88), in: RoundedRectangle(cornerRadius: 18))
            }
        }
        .onAppear(perform: configureWebView)
    }

    private func configureWebView() {
        guard webView == nil else { return }

        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let view = WKWebView(frame: .zero, configuration: config)
        view.backgroundColor = .black
        view.isOpaque = false
        view.scrollView.backgroundColor = .black
        view.allowsBackForwardNavigationGestures = true
        let coordinator = WebViewCoordinator.shared
        coordinator.configure(
            onStart: { isLoading = true; loadError = false },
            onFinish: { isLoading = false },
            onError: { isLoading = false; loadError = true }
        )
        view.navigationDelegate = coordinator
        view.uiDelegate = coordinator
        view.load(URLRequest(url: URL(string: "https://majed-vip.site/")!))
        webView = view
    }
}

private struct WebViewContainer: UIViewRepresentable {
    let webView: WKWebView
    func makeUIView(context: Context) -> WKWebView { webView }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

private final class WebViewCoordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
    static let shared = WebViewCoordinator()
    private var onStart: (() -> Void)?
    private var onFinish: (() -> Void)?
    private var onError: (() -> Void)?

    override init() { super.init() }

    func configure(onStart: @escaping () -> Void,
                   onFinish: @escaping () -> Void,
                   onError: @escaping () -> Void) {
        self.onStart = onStart
        self.onFinish = onFinish
        self.onError = onError
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        onStart?()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        onFinish?()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        onError?()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        onError?()
    }

    // Allow pages that open links/popups in a new window to remain inside the app.
    func webView(_ webView: WKWebView,
                 createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction,
                 windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        return nil
    }
}
