import Foundation

enum AppSection: String, CaseIterable, Identifiable {
    case simple
    case script
    case recorder
    case imageTargets
    case permissions
    case hotkeys
    case language
    case about

    var id: String { rawValue }

    func title(language: AppLanguage) -> String {
        switch self {
        case .simple: language.text("Simple")
        case .script: language.text("Multi-point")
        case .recorder: language.text("Recorder")
        case .imageTargets: language.text("Image Targets")
        case .permissions: language.text("Permissions")
        case .hotkeys: language.text("Hotkeys")
        case .language: language.text("Language")
        case .about: language.text("About")
        }
    }

    func subtitle(language: AppLanguage) -> String {
        switch self {
        case .simple: language.text("Start fast")
        case .script: language.text("Ordered actions")
        case .recorder: language.text("Capture clicks")
        case .imageTargets: language.text("Visual triggers")
        case .permissions: language.text("macOS access")
        case .hotkeys: language.text("Custom shortcuts")
        case .language: language.text("Vietnamese support")
        case .about: language.text("Author info")
        }
    }

    var systemImage: String {
        switch self {
        case .simple: "cursorarrow.click"
        case .script: "point.3.connected.trianglepath.dotted"
        case .recorder: "record.circle"
        case .imageTargets: "viewfinder"
        case .permissions: "lock.shield"
        case .hotkeys: "keyboard.badge.ellipsis"
        case .language: "globe"
        case .about: "info.circle"
        }
    }
}
