import AppKit
import Vision
import Combine
import Carbon
import ImageIO

// MARK: - Snip history item

struct Snip: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let date: Date
    var preview: String { text.replacingOccurrences(of: "\n", with: " ").prefix(40).description }
}

// MARK: - Model

final class SnipModel: ObservableObject {
    @Published var history: [Snip] = []
    @Published var lastText: String = ""
    @Published var busy: Bool = false

    private let maxHistory = 15

    func capture() {
        guard !busy else { return }
        if !CGPreflightScreenCaptureAccess() {
            CGRequestScreenCaptureAccess()
            return
        }
        busy = true
        let path = "/tmp/snipsnap.png"
        try? FileManager.default.removeItem(atPath: path)

        let task = Process()
        task.launchPath = "/usr/sbin/screencapture"
        task.arguments = ["-i", "-x", path]
        task.terminationHandler = { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.busy = false
                guard FileManager.default.fileExists(atPath: path) else { return }
                self.recognize(path: path)
            }
        }
        do { try task.run() } catch {
            busy = false
        }
    }

    private func recognize(path: String) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)) else { return }
            guard let src = CGImageSourceCreateWithData(data as CFData, nil),
                  let cg = CGImageSourceCreateImageAtIndex(src, 0, nil) else { return }
            func run(level: VNRequestTextRecognitionLevel) -> [String]? {
                let request = VNRecognizeTextRequest()
                request.recognitionLevel = level
                request.usesLanguageCorrection = true
                let handler = VNImageRequestHandler(cgImage: cg, options: [:])
                do { try handler.perform([request]) } catch { return nil }
                return request.results?.compactMap { $0.topCandidates(1).first?.string }
            }
            let lines = run(level: .fast) ?? []
            let text = lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { try? FileManager.default.removeItem(atPath: path); return }
            DispatchQueue.main.async {
                let pb = NSPasteboard.general
                pb.clearContents()
                pb.setString(text, forType: .string)
                self?.lastText = text
                let item = Snip(text: text, date: Date())
                self?.history.insert(item, at: 0)
                if (self?.history.count ?? 0) > 15 { self?.history.removeLast() }
                NotificationCenter.default.post(name: .snipCompleted, object: text)
            }
            try? FileManager.default.removeItem(atPath: path)
        }
    }

    func recopy(_ snip: Snip) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(snip.text, forType: .string)
        lastText = snip.text
    }
}

extension Notification.Name {
    static let snipCompleted = Notification.Name("snipCompleted")
}

// MARK: - Global hotkey (Command-Shift-2)

final class HotKeyCenter {
    static let shared = HotKeyCenter()
    var onPress: (() -> Void)?
    private var hotKeyRef: EventHotKeyRef?
    private var handlerRef: EventHandlerRef?

    private init() {}

    func register() {
        let p = Unmanaged.passUnretained(self).toOpaque()
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        _ = InstallEventHandler(GetApplicationEventTarget(), hotKeyHandler, 1, &spec, p, &handlerRef)
        let id = EventHotKeyID(signature: OSType(0x534E4950), id: 1) // "SNIP"
        _ = RegisterEventHotKey(UInt32(kVK_ANSI_2), UInt32(cmdKey | shiftKey), id, GetApplicationEventTarget(), 0, &hotKeyRef)
    }
}

private func hotKeyHandler(_ call: EventHandlerCallRef?, _ event: EventRef?, _ userData: UnsafeMutableRawPointer?) -> OSStatus {
    if let userData = userData {
        let c = Unmanaged<HotKeyCenter>.fromOpaque(userData).takeUnretainedValue()
        DispatchQueue.main.async { c.onPress?() }
    }
    return noErr
}
