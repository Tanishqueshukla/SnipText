import AppKit
import Combine

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var model = SnipModel()
    private var statusItem: NSStatusItem?
    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        HotKeyCenter.shared.onPress = { [weak self] in self?.model.capture() }
        HotKeyCenter.shared.register()

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.title = "✂︎"
        statusItem = item

        rebuildMenu()
        model.$history.receive(on: RunLoop.main).sink { [weak self] _ in self?.rebuildMenu() } .store(in: &cancellables)
        model.$lastText.receive(on: RunLoop.main).sink { [weak self] t in
            guard !t.isEmpty else { return }
            ToastPanel.shared.show("Copied \(t.count) characters")
            self?.rebuildMenu()
        } .store(in: &cancellables)

        NotificationCenter.default.addObserver(forName: .snipCompleted, object: nil, queue: .main) { [weak self] note in
            if let t = note.object as? String { ToastPanel.shared.show("Copied \(t.count) characters") }
            self?.rebuildMenu()
        }
    }

    private func rebuildMenu() {
        let menu = NSMenu()
        let capture = NSMenuItem(title: "Capture Text from Screen", action: #selector(doCapture), keyEquivalent: "")
        capture.target = self
        menu.addItem(capture)
        let hint = NSMenuItem(title: "Hotkey: ⌘ ⇧ 2", action: nil, keyEquivalent: "")
        hint.isEnabled = false
        menu.addItem(hint)
        menu.addItem(.separator())

        if !model.history.isEmpty {
            let h = NSMenuItem(title: "History", action: nil, keyEquivalent: "")
            let sub = NSMenu()
            for snip in model.history {
                let it = NSMenuItem(title: snip.preview, action: #selector(recopy(_:)), keyEquivalent: "")
                it.target = self
                it.representedObject = snip
                sub.addItem(it)
            }
            h.submenu = sub
            menu.addItem(h)
            menu.addItem(.separator())
        }

        let quit = NSMenuItem(title: "Quit SnipText", action: #selector(quit), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
        statusItem?.menu = menu
    }

    @objc private func doCapture() { model.capture() }
    @objc private func recopy(_ sender: NSMenuItem) {
        if let s = sender.representedObject as? Snip { model.recopy(s) }
    }
    @objc private func quit() { NSApp.terminate(nil) }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool { true }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
