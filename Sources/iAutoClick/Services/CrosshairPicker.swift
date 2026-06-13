import AppKit
import SwiftUI

@MainActor
final class CrosshairPicker {
    private var panel: NSPanel?

    func show(onSelect: @escaping (CGPoint) -> Void) {
        panel?.close()

        let mouse = NSEvent.mouseLocation
        let frame = NSRect(x: mouse.x - 48, y: mouse.y - 48, width: 96, height: 96)
        let panel = NSPanel(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        panel.isFloatingPanel = true
        panel.level = .floating
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.isMovableByWindowBackground = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        panel.contentView = NSHostingView(
            rootView: CrosshairOverlay(
                onUse: { [weak panel] in
                    guard let panel else { return }
                    let appKitPoint = CGPoint(x: panel.frame.midX, y: panel.frame.midY)
                    onSelect(MouseCoordinateService.appKitToQuartz(appKitPoint))
                    panel.close()
                },
                onClose: { [weak panel] in
                    panel?.close()
                }
            )
        )

        self.panel = panel
        panel.orderFrontRegardless()
    }
}
