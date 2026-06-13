import CoreGraphics
import Foundation

struct ClickTarget: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var x: Double
    var y: Double
    var clickCount: Int
    var delayBeforeMilliseconds: Int
    var isEnabled: Bool

    static let sample = ClickTarget(
        name: "Point A",
        x: 640,
        y: 420,
        clickCount: 1,
        delayBeforeMilliseconds: 250,
        isEnabled: true
    )

    var point: CGPoint {
        CGPoint(x: x, y: y)
    }
}
