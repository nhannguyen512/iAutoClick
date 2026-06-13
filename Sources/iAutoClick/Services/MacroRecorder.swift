import AppKit
import Foundation

@MainActor
final class MacroRecorder: ObservableObject {
    @Published private(set) var isRecording = false
    @Published private(set) var steps: [MacroStep] = []

    private var monitor: Any?
    private var startedAt: Date?

    func start() {
        stop()
        steps = []
        startedAt = Date()
        isRecording = true

        monitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .keyDown]) { [weak self] event in
            Task { @MainActor in
                self?.record(event)
            }
        }
    }

    func stop() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
        }

        monitor = nil
        startedAt = nil
        isRecording = false
    }

    func clear() {
        steps = []
    }

    private func record(_ event: NSEvent) {
        guard let startedAt else { return }

        let elapsed = Int(Date().timeIntervalSince(startedAt) * 1000)
        let point = MouseCoordinateService.currentQuartzPoint

        switch event.type {
        case .leftMouseDown:
            steps.append(MacroStep(kind: .leftClick, elapsedMilliseconds: elapsed, x: point.x, y: point.y, keyCode: nil))
        case .rightMouseDown:
            steps.append(MacroStep(kind: .rightClick, elapsedMilliseconds: elapsed, x: point.x, y: point.y, keyCode: nil))
        case .keyDown:
            steps.append(MacroStep(kind: .keyDown, elapsedMilliseconds: elapsed, x: point.x, y: point.y, keyCode: event.keyCode))
        default:
            break
        }
    }
}
