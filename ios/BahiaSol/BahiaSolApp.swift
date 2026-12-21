// Bahía Sol — application iPhone / iPad.
// Le jeu complet (BahiaSol.html) est intégré dans l'app et tourne hors ligne, en plein écran et en paysage.
import SwiftUI
import WebKit
import AVFoundation

@main
struct BahiaSolApp: App {
    init() {
        // le son du jeu joue même quand l'iPhone est en mode silencieux
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    var body: some Scene {
        WindowGroup {
            GameView()
                .ignoresSafeArea()
                .background(Color.black)
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)   // barre d'accueil masquée
                .defersSystemGestures(on: .all)      // pas de geste système par erreur en jouant
                .onAppear { UIApplication.shared.isIdleTimerDisabled = true } // l'écran ne s'éteint pas en jouant
        }
    }
}

struct GameView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.websiteDataStore = .default()   // sauvegardes conservées entre les parties

        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = .black
        web.scrollView.backgroundColor = .black
        web.scrollView.isScrollEnabled = false
        web.scrollView.bounces = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.pinchGestureRecognizer?.isEnabled = false
        web.allowsBackForwardNavigationGestures = false
        web.allowsLinkPreview = false
        if #available(iOS 16.4, *) { web.isInspectable = true }

        if let url = Bundle.main.url(forResource: "BahiaSol", withExtension: "html"),
           let html = try? String(contentsOf: url, encoding: .utf8) {
            // adresse fixe : les sauvegardes (localStorage) restent attachées au jeu
            web.loadHTMLString(html, baseURL: URL(string: "https://bahiasol.local/"))
        } else {
            web.loadHTMLString("<body style='background:#000;color:#fff;font:20px -apple-system;padding:40px'>Fichier du jeu introuvable (BahiaSol.html).</body>", baseURL: nil)
        }
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
