import SwiftUI
import WebKit

@main
struct FarmazieApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
        }
    }
}

/// Farm im Hintergrund laden, solange der Ladebildschirm davor liegt.
struct RootView: View {
    @State private var ready = false
    @State private var showLoader = true

    var body: some View {
        ZStack {
            FarmView { finishLoading() }
                .ignoresSafeArea()
            if showLoader {
                LoadingView(done: ready)
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
        }
        .task {
            // Sicherheitsnetz, falls die Seite sich nie meldet
            try? await Task.sleep(for: .seconds(25))
            finishLoading()
        }
    }

    private func finishLoading() {
        guard !ready else { return }
        ready = true
        Task {
            try? await Task.sleep(for: .milliseconds(650))
            withAnimation(.easeOut(duration: 0.5)) { showLoader = false }
        }
    }
}

// MARK: - Ladebildschirm

struct LoadingView: View {
    var done: Bool
    @State private var spin = false
    @State private var progress: CGFloat = 0.04
    @State private var tip = LoadingView.tips.randomElement()!

    static let tips = [
        "Willkommen zurück auf deiner Farm!",
        "Tipp: Der gelbe Pfeil zeigt dir, wo es losgeht.",
        "Tipp: Mit zwei Fingern kannst du die Farm zoomen.",
        "Die Hühner haben heute extra früh gelegt.",
        "Psst … auf der Farm wartet eine Überraschung."
    ]

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            ZStack {
                LinearGradient(colors: [Color(hex: 0x6FC6FF), Color(hex: 0xD3EEFF)], startPoint: .top, endPoint: .bottom)
                Canvas { ctx, size in
                    let w = size.width, hh = size.height
                    ctx.fill(Path(ellipseIn: CGRect(x: -w * 0.45, y: hh * 0.62, width: w * 1.4, height: hh * 0.75)), with: .color(Color(hex: 0x6CC23A)))
                    ctx.fill(Path(ellipseIn: CGRect(x: w * 0.15, y: hh * 0.75, width: w * 1.3, height: hh * 0.7)), with: .color(Color(hex: 0x4FA52C)))
                    ctx.fill(Path(ellipseIn: CGRect(x: w * 0.02, y: hh * 0.7, width: w * 0.36, height: hh * 0.12)), with: .color(.white.opacity(0.85)))
                    ctx.fill(Path(ellipseIn: CGRect(x: w * 0.66, y: hh * 0.82, width: w * 0.3, height: hh * 0.1)), with: .color(.white.opacity(0.8)))
                }
                SnowView()

                HStack(spacing: geo.size.width * 0.05) {
                    // Glücksrad
                    ZStack(alignment: .top) {
                        WheelDrawing()
                            .rotationEffect(.degrees(spin ? 360 : 0))
                            .animation(.linear(duration: 6).repeatForever(autoreverses: false), value: spin)
                        Pointer()
                            .fill(Color(hex: 0xE0393E))
                            .overlay(Pointer().stroke(Color(hex: 0x7A1418), lineWidth: 3))
                            .frame(width: h * 0.07, height: h * 0.09)
                            .offset(y: -h * 0.03)
                    }
                    .frame(width: h * 0.52, height: h * 0.52)
                    .shadow(color: .black.opacity(0.25), radius: 10, y: 8)

                    VStack(spacing: h * 0.035) {
                        Text("Farmazie")
                            .font(.system(size: h * 0.17, weight: .black, design: .rounded))
                            .foregroundStyle(LinearGradient(colors: [Color(hex: 0xB7F35A), Color(hex: 0x4FB52A)], startPoint: .top, endPoint: .bottom))
                            .shadow(color: Color(hex: 0x1F5E12), radius: 0, x: 0, y: 5)
                            .shadow(color: .black.opacity(0.25), radius: 8, y: 6)
                        LoadingBar(progress: progress)
                            .frame(width: h * 0.85, height: h * 0.1)
                    }
                }
                .offset(y: -h * 0.06)

                Text(tip)
                    .font(.system(size: h * 0.048, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.55), radius: 0, x: 0, y: 2)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, h * 0.07)
            }
            .frame(width: geo.size.width, height: h)
            .clipped()
        }
        .onAppear {
            spin = true
            withAnimation(.easeOut(duration: 7)) { progress = 0.88 }
        }
        .onChange(of: done) { _, isDone in
            if isDone { withAnimation(.easeInOut(duration: 0.5)) { progress = 1 } }
        }
    }
}

struct LoadingBar: View {
    var progress: CGFloat

    var body: some View {
        GeometryReader { geo in
            let r = geo.size.height / 2
            ZStack(alignment: .leading) {
                Capsule().fill(Color(hex: 0x2E6FA8))
                Capsule().fill(LinearGradient(colors: [Color(hex: 0xFFF07A), Color(hex: 0xFFC21F)], startPoint: .top, endPoint: .bottom))
                    .frame(width: max(geo.size.height, geo.size.width * progress))
                    .padding(r * 0.22)
                Text("Lädt …")
                    .font(.system(size: geo.size.height * 0.5, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.6), radius: 0, x: 0, y: 2)
                    .frame(maxWidth: .infinity)
            }
            .overlay(Capsule().stroke(.white, lineWidth: 4))
            .shadow(color: .black.opacity(0.25), radius: 4, y: 3)
        }
    }
}

struct WheelDrawing: View {
    private let colors: [UInt32] = [0x9B6AD6, 0x4CAF3E, 0xFFD23F, 0x3D8FE0, 0xFDF6E3, 0x4CAF3E, 0xFFD23F, 0x3D8FE0, 0xFDF6E3, 0x4CAF3E, 0xFFD23F, 0x3D8FE0]

    var body: some View {
        GeometryReader { geo in
            let d = min(geo.size.width, geo.size.height)
            ZStack {
                Circle().fill(Color(hex: 0x13564D))
                Circle().fill(Color(hex: 0xF4EFE2)).padding(d * 0.035)
                ForEach(0..<12, id: \.self) { i in
                    Slice(index: i, count: 12)
                        .fill(Color(hex: colors[i]))
                        .overlay(Slice(index: i, count: 12).stroke(.white, lineWidth: 2))
                        .padding(d * 0.05)
                }
                Image(systemName: "star.fill")
                    .font(.system(size: d * 0.1))
                    .foregroundStyle(Color(hex: 0xFFD23F))
                    .shadow(color: Color(hex: 0xC46D00), radius: 0, x: 1, y: 1)
                    .offset(y: -d * 0.33)
                Circle().fill(Color(hex: 0x1B4A9A)).frame(width: d * 0.3)
                Circle().fill(Color(hex: 0x2F6FD6)).frame(width: d * 0.24)
                Circle().fill(Color(hex: 0x8CC3FF)).frame(width: d * 0.14)
            }
            .frame(width: d, height: d)
        }
    }
}

struct Slice: Shape {
    let index: Int, count: Int
    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY), r = min(rect.width, rect.height) / 2
        let step = 360.0 / Double(count), start = Double(index) * step - step / 2 - 90
        var p = Path()
        p.move(to: c)
        p.addArc(center: c, radius: r, startAngle: .degrees(start), endAngle: .degrees(start + step), clockwise: false)
        p.closeSubpath()
        return p
    }
}

struct Pointer: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct SnowView: View {
    private struct Flake { let x, speed, size, drift, phase: Double }
    private let flakes: [Flake] = (0..<70).map { _ in
        Flake(x: .random(in: 0...1), speed: .random(in: 0.05...0.14), size: .random(in: 2...5), drift: .random(in: 6...18), phase: .random(in: 0...1))
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { ctx, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                for f in flakes {
                    let y = (f.phase + t * f.speed).truncatingRemainder(dividingBy: 1) * (size.height + 20) - 10
                    let x = f.x * size.width + sin(t * 0.8 + f.phase * 6) * f.drift
                    ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: f.size, height: f.size)), with: .color(.white.opacity(0.85)))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

// MARK: - Farm

/// Zeigt die Farm (Web/index.html im App-Bundle) im Vollbild und meldet, wenn sie fertig aufgebaut ist.
struct FarmView: UIViewRepresentable {
    var onReady: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onReady: onReady) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.userContentController.add(context.coordinator, name: "ready")

        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = true
        web.backgroundColor = UIColor(red: 0.31, green: 0.54, blue: 0.23, alpha: 1)
        web.scrollView.isScrollEnabled = false
        web.scrollView.bounces = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.pinchGestureRecognizer?.isEnabled = false
        #if DEBUG
        web.isInspectable = true
        #endif

        if let page = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "Web") {
            web.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
        }
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler {
        let onReady: () -> Void
        init(onReady: @escaping () -> Void) { self.onReady = onReady }

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            DispatchQueue.main.async { self.onReady() }
        }
    }
}
