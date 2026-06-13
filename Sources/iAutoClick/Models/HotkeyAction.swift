import AppKit
import Foundation

enum HotkeyAction: CaseIterable, Identifiable {
    case toggleRunning
    case capturePoint
    case addMultiPoint
    case toggleRecording
    case quitApp

    var id: String {
        switch self {
        case .toggleRunning: "toggleRunning"
        case .capturePoint: "capturePoint"
        case .addMultiPoint: "addMultiPoint"
        case .toggleRecording: "toggleRecording"
        case .quitApp: "quitApp"
        }
    }

    func title(language: AppLanguage) -> String {
        switch self {
        case .toggleRunning: language.text("Start / Stop")
        case .capturePoint: language.text("Capture current mode point")
        case .addMultiPoint: language.text("Add multi-point target")
        case .toggleRecording: language.text("Record / Stop recorder")
        case .quitApp: language.text("Quit app")
        }
    }

    func detail(language: AppLanguage) -> String {
        switch self {
        case .toggleRunning: language.text("Toggle the selected run mode while another app is focused.")
        case .capturePoint: language.text("Simple mode replaces the target; multi-point mode appends a new point.")
        case .addMultiPoint: language.text("Always appends the current mouse position to the multi-point list.")
        case .toggleRecording: language.text("Starts or stops the macro recorder without opening the app.")
        case .quitApp: language.text("Emergency exit if a shortcut collides or the app keeps running.")
        }
    }

    var defaultBinding: HotkeyBinding {
        switch self {
        case .toggleRunning:
            HotkeyBinding(keyCode: 1, modifiers: [.control, .option, .shift])
        case .capturePoint:
            HotkeyBinding(keyCode: 8, modifiers: [.control, .option, .shift])
        case .addMultiPoint:
            HotkeyBinding(keyCode: 46, modifiers: [.control, .option, .shift])
        case .toggleRecording:
            HotkeyBinding(keyCode: 15, modifiers: [.control, .option, .shift])
        case .quitApp:
            HotkeyBinding(keyCode: 53, modifiers: [.control, .option, .shift])
        }
    }
}

struct HotkeyBinding: Codable, Equatable {
    struct Modifiers: OptionSet, Codable, Equatable {
        let rawValue: Int

        static let command = Modifiers(rawValue: 1 << 0)
        static let option = Modifiers(rawValue: 1 << 1)
        static let control = Modifiers(rawValue: 1 << 2)
        static let shift = Modifiers(rawValue: 1 << 3)

        init(rawValue: Int) {
            self.rawValue = rawValue
        }
    }

    var keyCode: UInt16
    var modifiers: Modifiers

    init(keyCode: UInt16, modifiers: Modifiers) {
        self.keyCode = keyCode
        self.modifiers = modifiers
    }

    init?(event: NSEvent) {
        let modifiers = Modifiers(eventFlags: event.modifierFlags)
        guard modifiers.isValidShortcutModifier, let key = Self.keyName(for: event.keyCode) else { return nil }

        self.keyCode = event.keyCode
        self.modifiers = modifiers
        _ = key
    }

    var displayString: String {
        displayComponents.joined(separator: " + ")
    }

    var displayComponents: [String] {
        modifiers.displayNames + [Self.keyName(for: keyCode) ?? "#\(keyCode)"]
    }

    var isValid: Bool {
        modifiers.isValidShortcutModifier && Self.keyName(for: keyCode) != nil
    }

    func matches(_ event: NSEvent) -> Bool {
        guard event.type == .keyDown, !event.isARepeat else { return false }
        return keyCode == event.keyCode && modifiers == Modifiers(eventFlags: event.modifierFlags)
    }

    private static func keyName(for keyCode: UInt16) -> String? {
        switch keyCode {
        case 0: "A"
        case 1: "S"
        case 2: "D"
        case 3: "F"
        case 4: "H"
        case 5: "G"
        case 6: "Z"
        case 7: "X"
        case 8: "C"
        case 9: "V"
        case 11: "B"
        case 12: "Q"
        case 13: "W"
        case 14: "E"
        case 15: "R"
        case 16: "Y"
        case 17: "T"
        case 18: "1"
        case 19: "2"
        case 20: "3"
        case 21: "4"
        case 22: "6"
        case 23: "5"
        case 24: "="
        case 25: "9"
        case 26: "7"
        case 27: "-"
        case 28: "8"
        case 29: "0"
        case 31: "O"
        case 32: "U"
        case 34: "I"
        case 35: "P"
        case 37: "L"
        case 38: "J"
        case 40: "K"
        case 45: "N"
        case 46: "M"
        case 49: "Space"
        case 53: "Esc"
        case 123: "←"
        case 124: "→"
        case 125: "↓"
        case 126: "↑"
        default: nil
        }
    }
}

extension HotkeyBinding.Modifiers {
    init(eventFlags: NSEvent.ModifierFlags) {
        var modifiers: Self = []
        if eventFlags.contains(.command) {
            modifiers.insert(.command)
        }
        if eventFlags.contains(.option) {
            modifiers.insert(.option)
        }
        if eventFlags.contains(.control) {
            modifiers.insert(.control)
        }
        if eventFlags.contains(.shift) {
            modifiers.insert(.shift)
        }

        self = modifiers
    }

    var isValidShortcutModifier: Bool {
        !isEmpty
    }

    var displayNames: [String] {
        var pieces: [String] = []
        if contains(.control) {
            pieces.append("Ctrl")
        }
        if contains(.option) {
            pieces.append("Option")
        }
        if contains(.shift) {
            pieces.append("Shift")
        }
        if contains(.command) {
            pieces.append("Command")
        }
        return pieces
    }
}
