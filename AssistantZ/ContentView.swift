import SwiftUI
import Speech
import AVFoundation

// 🧠 SpeechRecognizer Class — untuk real-time speech to text
final class SpeechRecognizer: ObservableObject {
    @Published var transcript: String = ""

    private var audioEngine = AVAudioEngine()
    private var request = SFSpeechAudioBufferRecognitionRequest()
    private var recognitionTask: SFSpeechRecognitionTask?
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var lastCommandTime: Date?

    func startListening() {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            guard authStatus == .authorized else {
                print("❌ Speech recognition not authorized")
                return
            }
            DispatchQueue.main.async { self.beginSession() }
        }
    }

    private func beginSession() {
        let node = audioEngine.inputNode
        let recordingFormat = node.outputFormat(forBus: 0)
        node.removeTap(onBus: 0)
        node.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            self.request.append(buffer)
        }

        audioEngine.prepare()
        try? audioEngine.start()

        recognitionTask = recognizer?.recognitionTask(with: request) { result, error in
            if let result = result {
                let spokenText = result.bestTranscription.formattedString.lowercased()
                DispatchQueue.main.async {
                    self.transcript = spokenText
                    self.handleCommand(spokenText)
                    self.resetTranscriptAfterDelay()  // 🧠 Kosongkan setelah beberapa detik
                }
            } else if let error = error {
                print("❌ Recognition error: \(error.localizedDescription)")
            }
        }
    }

    private func resetTranscriptAfterDelay() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.transcript = ""
        }
    }
    
    private func resetTranscript() {
        self.transcript = ""
        print("✅ Cleared \(self.transcript)")
    }

    private func handleCommand(_ text: String) {
        let lowercased = text.lowercased()
        
        print("Command: \(self.transcript)")

        // ⏸️ Cooldown 3 detik
        if let last = lastCommandTime, Date().timeIntervalSince(last) < 3 {
            return
        }
        
        if lowercased.contains("clear") {
            self.resetTranscript()
            return
        }

        // ✅ Shortcut Notes
        if lowercased.contains("buka notes") || lowercased.contains("open notes") {
            openApplication(named: "Notes")
            lastCommandTime = Date()
            return
        }
        
        if lowercased.contains("tutup notes") || lowercased.contains("close notes") || lowercased.contains("clothes note") || lowercased.contains("clothes notes") || lowercased.contains("clothes not") || lowercased.contains("close not") {
            closeApplication(named: "Notes")
            lastCommandTime = Date()
            return
        }
        
        // 🟢 Buka aplikasi (buka / open)
        if lowercased.starts(with: "buka ") {
            let appName = lowercased.replacingOccurrences(of: "buka ", with: "")
            openApplication(named: appName)
            lastCommandTime = Date()
            return
        }

        if lowercased.starts(with: "open ") {
            let appName = lowercased.replacingOccurrences(of: "open ", with: "")
            openApplication(named: appName)
            lastCommandTime = Date()
            return
        }

        // 🔴 Tutup aplikasi (tutup / close / quit)
        if lowercased.starts(with: "tutup ") {
            let appName = lowercased.replacingOccurrences(of: "tutup ", with: "")
            closeApplication(named: appName)
            lastCommandTime = Date()
            return
        }

        if lowercased.starts(with: "close ") {
            let appName = lowercased.replacingOccurrences(of: "close ", with: "")
            closeApplication(named: appName)
            lastCommandTime = Date()
            return
        }

        if lowercased.starts(with: "quit ") {
            let appName = lowercased.replacingOccurrences(of: "quit ", with: "")
            closeApplication(named: appName)
            lastCommandTime = Date()
            return
        }
        
    }

    // 🧠 Buka aplikasi
    private func openApplication(named name: String) {
        let workspace = NSWorkspace.shared
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines).capitalized

        let possiblePaths = [
            "/System/Applications/\(cleanName).app",
            "/Applications/\(cleanName).app",
            "/Applications/Utilities/\(cleanName).app"
        ]

        for path in possiblePaths {
            if FileManager.default.fileExists(atPath: path) {
                let url = URL(fileURLWithPath: path)
                let config = NSWorkspace.OpenConfiguration()
                workspace.openApplication(at: url, configuration: config) { _, error in
                    if let error = error {
                        print("❌ Gagal membuka \(cleanName): \(error.localizedDescription)")
                    } else {
                        print("✅ Membuka \(cleanName)")
                    }
                }
                return
            }
        }
        
        self.transcript = ""

        print("⚠️ Aplikasi \(cleanName) tidak ditemukan.")
    }

    // 🔴 Tutup aplikasi
    private func closeApplication(named name: String) {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines).capitalized
        let runningApps = NSWorkspace.shared.runningApplications

        if let targetApp = runningApps.first(where: {
            $0.localizedName?.lowercased() == cleanName.lowercased()
        }) {
            if !targetApp.terminate() {
                // Kalau gagal terminate biasa, coba force
                targetApp.forceTerminate()
            }
            print("🛑 Menutup \(cleanName)")
        } else {
            print("⚠️ Aplikasi \(cleanName) tidak sedang berjalan.")
        }
    }

    func stopListening() {
        audioEngine.stop()
        request.endAudio()
        recognitionTask?.cancel()
    }
}

// 🪄 Tampilan utama — mirip pop-up Siri
struct ContentView: View {
    @State private var appear = false
    @State private var siriGlow = false
    @StateObject private var speechRecognizer = SpeechRecognizer()

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 16) {
                Text("Go ahead, I’m listening...")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.top, 16)

                // 🌐 Siri orb animasi
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color.white.opacity(0.3),
                                    Color.purple.opacity(0.2),
                                    Color.blue.opacity(0.1),
                                    Color.clear
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: 100
                            )
                        )
                        .frame(width: 120, height: 120)
                        .scaleEffect(siriGlow ? 1.1 : 0.9)
                        .opacity(siriGlow ? 1 : 0.8)
                        .animation(
                            .easeInOut(duration: 1.4).repeatForever(autoreverses: true),
                            value: siriGlow
                        )

                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [.purple, .blue, .pink]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 70, height: 70)
                        .shadow(color: .white.opacity(0.6), radius: 10)
                }
                .padding(.bottom, 8)

                // ✍️ Real-time teks dari suara
                Text(speechRecognizer.transcript.isEmpty ? "..." : speechRecognizer.transcript)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 340)
                    .lineLimit(2)
                    .truncationMode(.tail)
            }
            .frame(width: 400, height: 220)
            .background(
                VisualEffectView(material: .hudWindow, blendingMode: .behindWindow, state: .active)
                    .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 40)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
            .shadow(radius: 12)
            .scaleEffect(appear ? 1 : 0.7)
            .opacity(appear ? 1 : 0)
            .animation(.spring(response: 0.45, dampingFraction: 0.8), value: appear)
            .onAppear {
                appear = true
                siriGlow = true
                speechRecognizer.startListening()
            }
            .onDisappear {
                speechRecognizer.stopListening()
            }

            // ❌ Tombol Close
            Button(action: {
                NSApplication.shared.keyWindow?.close()
            }) {
                Image(systemName: "xmark")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.85))
                    .background(.black.opacity(0.2))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .padding(20)
        }
    }
}

// 🔲 Blur background helper
struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode
    var state: NSVisualEffectView.State

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = state
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
        nsView.state = state
    }
}
