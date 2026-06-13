import AppKit
import CoreGraphics
import Foundation

@MainActor
final class ClickEngine {
    private var task: Task<Void, Never>?
    var onFinish: (() -> Void)?

    var isRunning: Bool {
        task != nil
    }

    var returnsMouseToOriginalPosition = false

    func stop() {
        task?.cancel()
        task = nil
    }

    func startSimple(target: ClickTarget, intervalMilliseconds: Int) {
        stop()
        task = Task { [weak self] in
            guard let self else { return }

            while !Task.isCancelled {
                await self.click(target: target)
                await self.sleep(milliseconds: intervalMilliseconds)
            }
        }
    }

    func startScript(targets: [ClickTarget], loops: Bool) {
        stop()
        let enabledTargets = targets.filter(\.isEnabled)
        guard !enabledTargets.isEmpty else { return }

        task = Task { [weak self] in
            guard let self else { return }

            repeat {
                for target in enabledTargets where !Task.isCancelled {
                    await self.sleep(milliseconds: target.delayBeforeMilliseconds)
                    await self.click(target: target)
                }
            } while loops && !Task.isCancelled

            if !loops {
                self.finish()
            }
        }
    }

    func play(steps: [MacroStep], loops: Bool) {
        stop()
        guard !steps.isEmpty else { return }
        let sortedSteps = steps.sorted { $0.elapsedMilliseconds < $1.elapsedMilliseconds }

        task = Task { [weak self] in
            guard let self else { return }

            repeat {
                var lastElapsed = 0

                for step in sortedSteps where !Task.isCancelled {
                    let delta = max(0, step.elapsedMilliseconds - lastElapsed)
                    await self.sleep(milliseconds: delta)
                    await self.perform(step: step)
                    lastElapsed = step.elapsedMilliseconds
                }
            } while loops && !Task.isCancelled

            if !loops {
                self.finish()
            }
        }
    }

    private func finish() {
        task = nil
        onFinish?()
    }

    private func click(target: ClickTarget) async {
        for index in 0..<max(1, target.clickCount) {
            postMouseClick(at: target.point, button: .left)

            if index < target.clickCount - 1 {
                await sleep(milliseconds: 80)
            }
        }
    }

    private func perform(step: MacroStep) async {
        switch step.kind {
        case .leftClick:
            postMouseClick(at: CGPoint(x: step.x, y: step.y), button: .left)
        case .rightClick:
            postMouseClick(at: CGPoint(x: step.x, y: step.y), button: .right)
        case .keyDown:
            if let keyCode = step.keyCode {
                postKey(keyCode: keyCode)
            }
        }
    }

    private func sleep(milliseconds: Int) async {
        let clamped = max(20, milliseconds)
        try? await Task.sleep(nanoseconds: UInt64(clamped) * 1_000_000)
    }

    private func postMouseClick(at point: CGPoint, button: CGMouseButton) {
        let originalPoint = returnsMouseToOriginalPosition ? currentMouseLocation() : nil
        let downType: CGEventType = button == .left ? .leftMouseDown : .rightMouseDown
        let upType: CGEventType = button == .left ? .leftMouseUp : .rightMouseUp

        CGEvent(mouseEventSource: nil, mouseType: downType, mouseCursorPosition: point, mouseButton: button)?
            .post(tap: .cghidEventTap)
        CGEvent(mouseEventSource: nil, mouseType: upType, mouseCursorPosition: point, mouseButton: button)?
            .post(tap: .cghidEventTap)

        if let originalPoint {
            CGWarpMouseCursorPosition(originalPoint)
        }
    }

    private func currentMouseLocation() -> CGPoint {
        MouseCoordinateService.currentQuartzPoint
    }

    private func postKey(keyCode: UInt16) {
        CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: true)?
            .post(tap: .cghidEventTap)
        CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: false)?
            .post(tap: .cghidEventTap)
    }
}
