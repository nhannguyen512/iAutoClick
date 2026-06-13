import AppKit
import Foundation

@MainActor
final class AutomationStore: ObservableObject {
    enum RunMode: String, CaseIterable, Identifiable {
        case simple
        case script
        case macro

        var id: String { rawValue }

        func title(language: AppLanguage) -> String {
            switch self {
            case .simple: language.text("Simple")
            case .script: language.text("Multi-point")
            case .macro: language.text("Recorder")
            }
        }
    }

    @Published var appLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(appLanguage.rawValue, forKey: "appLanguage")
            statusMessage = text("Ready")
        }
    }
    @Published var selection: AppSection? = .simple {
        didSet {
            syncRunModeFromSelection()
        }
    }
    @Published var runMode: RunMode = .simple {
        didSet {
            syncSelectionFromRunMode()
        }
    }
    @Published var simpleTarget = ClickTarget.sample
    @Published var intervalMilliseconds = 500
    @Published var returnsMouseToOriginalPosition = true {
        didSet {
            clickEngine.returnsMouseToOriginalPosition = returnsMouseToOriginalPosition
            UserDefaults.standard.set(returnsMouseToOriginalPosition, forKey: "returnsMouseToOriginalPosition")
        }
    }
    @Published var scriptTargets: [ClickTarget] = [
        ClickTarget(name: "Point A", x: 640, y: 420, clickCount: 1, delayBeforeMilliseconds: 250, isEnabled: true),
        ClickTarget(name: "Point B", x: 760, y: 420, clickCount: 1, delayBeforeMilliseconds: 1000, isEnabled: true)
    ]
    @Published var loops = true
    @Published var isRunning = false
    @Published var statusMessage: String
    @Published private(set) var hasAccessibilityAccess: Bool
    @Published var pendingHotkeyAction: HotkeyAction?
    @Published private var hotkeyBindings: [String: HotkeyBinding]

    let recorder = MacroRecorder()

    private let clickEngine = ClickEngine()
    private let crosshairPicker = CrosshairPicker()
    private let hotkeyMonitor = GlobalHotkeyMonitor()
    private let toastPresenter = ToastPresenter()
    private var isSyncingNavigation = false

    init() {
        let savedLanguage = UserDefaults.standard.string(forKey: "appLanguage")
            .flatMap(AppLanguage.init(rawValue:)) ?? .english
        appLanguage = savedLanguage
        statusMessage = savedLanguage.text("Ready")
        hasAccessibilityAccess = AccessibilityService.isTrusted
        hotkeyBindings = Self.loadHotkeyBindings()
        returnsMouseToOriginalPosition = UserDefaults.standard.object(forKey: "returnsMouseToOriginalPosition") as? Bool ?? true
        clickEngine.returnsMouseToOriginalPosition = returnsMouseToOriginalPosition

        clickEngine.onFinish = { [weak self] in
            self?.isRunning = false
            self?.statusMessage = self?.text("Finished.") ?? "Finished."
        }
    }

    func text(_ key: String) -> String {
        appLanguage.text(key)
    }

    private func syncRunModeFromSelection() {
        guard !isSyncingNavigation else { return }

        let nextMode: RunMode?
        switch selection {
        case .simple:
            nextMode = .simple
        case .script:
            nextMode = .script
        case .recorder:
            nextMode = .macro
        default:
            nextMode = nil
        }

        guard let nextMode, runMode != nextMode else { return }
        isSyncingNavigation = true
        runMode = nextMode
        isSyncingNavigation = false
    }

    private func syncSelectionFromRunMode() {
        guard !isSyncingNavigation else { return }

        let nextSelection: AppSection
        switch runMode {
        case .simple:
            nextSelection = .simple
        case .script:
            nextSelection = .script
        case .macro:
            nextSelection = .recorder
        }

        guard selection != nextSelection else { return }
        isSyncingNavigation = true
        selection = nextSelection
        isSyncingNavigation = false
    }

    func startHotkeys() {
        hotkeyMonitor.start { [weak self] event in
            self?.handleKeyEvent(event) ?? false
        }
    }

    func hotkeyBinding(for action: HotkeyAction) -> HotkeyBinding {
        hotkeyBindings[action.id] ?? action.defaultBinding
    }

    func beginEditingHotkey(_ action: HotkeyAction) {
        pendingHotkeyAction = action
        statusMessage = String(format: text("Press a new shortcut for %@."), action.title(language: appLanguage))
    }

    func cancelEditingHotkey() {
        pendingHotkeyAction = nil
        statusMessage = text("Ready")
    }

    func resetHotkeys() {
        hotkeyBindings = Self.defaultHotkeyBindings()
        saveHotkeyBindings()
        statusMessage = text("Hotkeys reset.")
        showToast(title: text("Hotkeys"), message: statusMessage, systemImage: "keyboard")
    }

    func refreshPermissions() {
        hasAccessibilityAccess = AccessibilityService.isTrusted
        statusMessage = hasAccessibilityAccess
            ? text("Accessibility access is enabled")
            : text("Accessibility access is required")
    }

    func requestAccessibility() {
        AccessibilityService.requestAccess()
        statusMessage = text("macOS may ask you to grant Accessibility access.")
        beginPermissionPolling()
    }

    func toggleRunning() {
        isRunning ? stop() : start()
    }

    func start() {
        refreshPermissions()

        guard hasAccessibilityAccess else {
            selection = .permissions
            statusMessage = text("Accessibility permission is not active. Open Permissions and grant it once.")
            showToast(title: text("Permissions"), message: statusMessage, systemImage: "lock.shield")
            return
        }

        switch runMode {
        case .simple:
            clickEngine.startSimple(target: simpleTarget, intervalMilliseconds: intervalMilliseconds)
            statusMessage = text("Simple click is running.")
        case .script:
            clickEngine.startScript(targets: scriptTargets, loops: loops)
            statusMessage = text("Multi-point script is running.")
        case .macro:
            clickEngine.play(steps: recorder.steps, loops: loops)
            statusMessage = text("Recorded macro is running.")
        }

        isRunning = clickEngine.isRunning
        showToast(title: text("Hotkey"), message: statusMessage, systemImage: "play.fill")
    }

    func stop() {
        clickEngine.stop()
        isRunning = false
        statusMessage = text("Stopped.")
        showToast(title: text("Hotkey"), message: statusMessage, systemImage: "stop.fill")
    }

    func captureCurrentPointer() {
        let point = MouseCoordinateService.currentQuartzPoint
        simpleTarget.x = point.x
        simpleTarget.y = point.y
        statusMessage = String(format: text("Target set to %d, %d."), Int(point.x), Int(point.y))
        showToast(title: text("Point captured"), message: statusMessage, systemImage: "location.viewfinder")
    }

    func capturePointForCurrentMode() {
        switch runMode {
        case .simple:
            captureCurrentPointer()
        case .script:
            addScriptTargetFromPointer(showConfirmation: true)
        case .macro:
            addScriptTargetFromPointer(showConfirmation: true)
        }
    }

    func showCrosshairPickerForSimpleTarget() {
        crosshairPicker.show { [weak self] point in
            self?.simpleTarget.x = point.x
            self?.simpleTarget.y = point.y
            self?.statusMessage = self?.text("Target set from crosshair.") ?? "Target set from crosshair."
        }
    }

    func addScriptTargetFromPointer(showConfirmation: Bool = false) {
        let point = MouseCoordinateService.currentQuartzPoint
        scriptTargets.append(
            ClickTarget(
                name: "Point \(scriptTargets.count + 1)",
                x: point.x,
                y: point.y,
                clickCount: 1,
                delayBeforeMilliseconds: 500,
                isEnabled: true
            )
        )
        statusMessage = String(format: text("Added point %d at %d, %d."), scriptTargets.count, Int(point.x), Int(point.y))

        if showConfirmation {
            showToast(title: text("Multi-point"), message: statusMessage, systemImage: "plus.viewfinder")
        }
    }

    func addScriptTargetFromCrosshair() {
        crosshairPicker.show { [weak self] point in
            guard let self else { return }
            self.scriptTargets.append(
                ClickTarget(
                    name: "Point \(self.scriptTargets.count + 1)",
                    x: point.x,
                    y: point.y,
                    clickCount: 1,
                    delayBeforeMilliseconds: 500,
                    isEnabled: true
                )
            )
        }
    }

    func removeScriptTargets(at offsets: IndexSet) {
        scriptTargets.remove(atOffsets: offsets)
        statusMessage = text("Point removed.")
    }

    func removeScriptTarget(id: ClickTarget.ID) {
        scriptTargets.removeAll { $0.id == id }
        statusMessage = text("Point removed.")
    }

    func clearScriptTargets() {
        scriptTargets.removeAll()
        statusMessage = text("All points cleared.")
    }

    func toggleRecording() {
        if recorder.isRecording {
            recorder.stop()
            statusMessage = text("Recording stopped.")
            showToast(title: text("Recorder"), message: statusMessage, systemImage: "stop.circle.fill")
        } else {
            refreshPermissions()

            guard hasAccessibilityAccess else {
                selection = .permissions
                statusMessage = text("Accessibility permission is not active. Open Permissions and grant it once.")
                showToast(title: text("Permissions"), message: statusMessage, systemImage: "lock.shield")
                return
            }

            recorder.start()
            runMode = .macro
            statusMessage = text("Recording started.")
            showToast(title: text("Recorder"), message: statusMessage, systemImage: "record.circle")
        }
    }

    func quitApp() {
        clickEngine.stop()
        recorder.stop()
        NSApp.terminate(nil)
    }

    private func handleKeyEvent(_ event: NSEvent) -> Bool {
        if let pendingHotkeyAction {
            guard let binding = HotkeyBinding(event: event), binding.isValid else {
                statusMessage = text("Shortcut needs at least one modifier and one supported key.")
                return true
            }

            if let duplicateAction = HotkeyAction.allCases.first(where: { $0 != pendingHotkeyAction && hotkeyBinding(for: $0) == binding }) {
                statusMessage = String(format: text("Shortcut already used by %@."), duplicateAction.title(language: appLanguage))
                showToast(title: text("Hotkeys"), message: statusMessage, systemImage: "exclamationmark.triangle")
                return true
            }

            hotkeyBindings[pendingHotkeyAction.id] = binding
            saveHotkeyBindings()
            self.pendingHotkeyAction = nil
            statusMessage = String(format: text("Shortcut set to %@."), binding.displayString)
            showToast(title: pendingHotkeyAction.title(language: appLanguage), message: statusMessage, systemImage: "keyboard")
            return true
        }

        guard let action = HotkeyAction.allCases.first(where: { hotkeyBinding(for: $0).matches(event) }) else {
            return false
        }

        if action == .quitApp {
            quitApp()
            return true
        }

        refreshPermissions()

        switch action {
        case .toggleRunning:
            toggleRunning()
        case .capturePoint:
            capturePointForCurrentMode()
        case .addMultiPoint:
            addScriptTargetFromPointer(showConfirmation: true)
        case .toggleRecording:
            toggleRecording()
        case .quitApp:
            quitApp()
        }

        return true
    }

    private func showToast(title: String, message: String, systemImage: String) {
        toastPresenter.show(title: title, message: message, systemImage: systemImage)
    }

    private static func defaultHotkeyBindings() -> [String: HotkeyBinding] {
        Dictionary(uniqueKeysWithValues: HotkeyAction.allCases.map { ($0.id, $0.defaultBinding) })
    }

    private static func loadHotkeyBindings() -> [String: HotkeyBinding] {
        guard let data = UserDefaults.standard.data(forKey: "hotkeyBindings"),
              let saved = try? JSONDecoder().decode([String: HotkeyBinding].self, from: data)
        else {
            return defaultHotkeyBindings()
        }

        var merged = defaultHotkeyBindings()
        for (key, value) in saved where value.isValid {
            merged[key] = value
        }
        return merged
    }

    private func saveHotkeyBindings() {
        if let data = try? JSONEncoder().encode(hotkeyBindings) {
            UserDefaults.standard.set(data, forKey: "hotkeyBindings")
        }
    }

    private func beginPermissionPolling() {
        Task { [weak self] in
            for _ in 0..<16 {
                try? await Task.sleep(nanoseconds: 500_000_000)
                await MainActor.run {
                    self?.refreshPermissions()
                }
            }
        }
    }
}
