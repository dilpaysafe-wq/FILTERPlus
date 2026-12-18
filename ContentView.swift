import SwiftUI
import WebKit

struct ContentView: View {
    @State private var address = "https://example.com"
    @State private var showStudio = false
    @State private var selectedLens = "Natural"
    @State private var beauty: Double = 0.35
    @State private var brightness: Double = 0
    @State private var webView = WKWebView()

    private let lenses = ["Natural", "Soft", "Glow", "Mono", "Warm", "Cool", "Dream", "Off"]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TextField("Enter website", text: $address)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)
                    .onSubmit(loadAddress)
                Button("Go", action: loadAddress)
            }.padding(8)

            BrowserView(webView: webView)

            HStack {
                Button { webView.goBack() } label: { Image(systemName: "chevron.left") }
                Button { webView.goForward() } label: { Image(systemName: "chevron.right") }
                Button { webView.reload() } label: { Image(systemName: "arrow.clockwise") }
                Spacer()
                Button(showStudio ? "Close Studio" : "Camera Studio") {
                    withAnimation { showStudio.toggle() }
                }
            }.padding()

            if showStudio {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Camera Studio").font(.headline)
                    Text("Choose a preview style")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(lenses, id: \.self) { lens in
                                Button(lens) { selectedLens = lens }
                                    .buttonStyle(.borderedProminent)
                                    .tint(selectedLens == lens ? .purple : .gray)
                            }
                        }
                    }
                    Text("Beauty")
                    Slider(value: $beauty, in: 0...1)
                    Text("Brightness")
                    Slider(value: $brightness, in: -1...1)
                    Text("Prototype only: these controls are UI placeholders. Live processed camera video is not implemented yet.")
                        .font(.footnote).foregroundStyle(.secondary)
                }.padding()
            }
        }
        .onAppear(perform: loadAddress)
    }

    private func loadAddress() {
        var value = address.trimmingCharacters(in: .whitespacesAndNewlines)
        if !value.contains("://") { value = "https://" + value }
        guard let url = URL(string: value) else { return }
        address = value
        webView.load(URLRequest(url: url))
    }
}

struct BrowserView: UIViewRepresentable {
    let webView: WKWebView
    func makeUIView(context: Context) -> WKWebView {
        webView.allowsBackForwardNavigationGestures = true
        webView.configuration.allowsInlineMediaPlayback = true
        return webView
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
