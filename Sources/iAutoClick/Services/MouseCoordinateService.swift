import AppKit
import CoreGraphics

enum MouseCoordinateService {
    static var currentQuartzPoint: CGPoint {
        CGEvent(source: nil)?.location ?? appKitToQuartz(NSEvent.mouseLocation)
    }

    static func appKitToQuartz(_ point: CGPoint) -> CGPoint {
        let screen = NSScreen.screens.first { $0.frame.contains(point) } ?? NSScreen.main
        guard let screen else { return point }

        return CGPoint(
            x: point.x,
            y: screen.frame.maxY - point.y + screen.frame.minY
        )
    }

    static func quartzToAppKit(_ point: CGPoint) -> CGPoint {
        let screen = NSScreen.screens.first { screen in
            point.x >= screen.frame.minX &&
            point.x <= screen.frame.maxX &&
            point.y >= screen.frame.minY &&
            point.y <= screen.frame.maxY
        } ?? NSScreen.main
        guard let screen else { return point }

        return CGPoint(
            x: point.x,
            y: screen.frame.maxY - point.y + screen.frame.minY
        )
    }
}
