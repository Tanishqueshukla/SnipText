import AppKit

// MARK: - Toast

final class ToastPanel {
    static let shared = ToastPanel()
    private var panel: NSPanel?

    func show(_ text: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.panel?.orderOut(nil)
            let w: CGFloat = 260
            let h: CGFloat = 52
            let frame = NSRect(x: 0, y: 0, width: w, height: h)
            let p = NSPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            p.isFloatingPanel = true
            p.level = .statusBar
            p.backgroundColor = .clear
            p.isOpaque = false
            p.hasShadow = true
            p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            let v = NSVisualEffectView(frame: NSRect(origin: .zero, size: frame.size))
            v.material = .hudWindow
            v.state = .active
            v.wantsLayer = true
            v.layer?.cornerRadius = 12
            let label = NSTextField(labelWithString: text)
            label.font = .systemFont(ofSize: 13, weight: .medium)
            label.textColor = .white
            label.alignment = .center
            label.frame = NSRect(x: 12, y: 14, width: w - 24, height: 24)
            v.addSubview(label)
            p.contentView = v
            if let screen = NSScreen.main {
                let sf = screen.visibleFrame
                p.setFrameOrigin(NSPoint(x: sf.maxX - w - 16, y: sf.maxY - h - 16))
            }
            p.orderFrontRegardless()
            self.panel = p
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak self] in
                guard let self = self else { return }
                self.panel?.orderOut(nil)
                self.panel = nil
            }
        }
    }
}
