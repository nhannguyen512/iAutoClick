import Foundation

struct MacroStep: Identifiable, Codable, Equatable {
    enum Kind: String, Codable {
        case leftClick
        case rightClick
        case keyDown
    }

    var id = UUID()
    var kind: Kind
    var elapsedMilliseconds: Int
    var x: Double
    var y: Double
    var keyCode: UInt16?

    func label(language: AppLanguage) -> String {
        switch kind {
        case .leftClick:
            language.text("Left click")
        case .rightClick:
            language.text("Right click")
        case .keyDown:
            String(format: language.text("Key %d"), keyCode ?? 0)
        }
    }
}
