import AppKit
import SwiftUI

@main
struct iAutoClickApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = AutomationStore()

    var body: some Scene {
        WindowGroup("iAutoClick", id: "main") {
            ContentView()
                .environmentObject(store)
                .font(.system(.body, design: .default))
                .frame(minWidth: 980, minHeight: 640)
        }
        .commands {
            CommandGroup(after: .appInfo) {
                Button(store.isRunning ? store.text("Stop Automation") : store.text("Start Automation")) {
                    store.toggleRunning()
                }
                .keyboardShortcut("s", modifiers: [.control, .option, .shift])
            }
        }

        MenuBarExtra("iAutoClick", systemImage: store.isRunning ? "cursorarrow.click.badge.clock" : "cursorarrow.click.2") {
            MenuBarControls()
                .environmentObject(store)
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
}

private struct MenuBarControls: View {
    @EnvironmentObject private var store: AutomationStore
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button(store.isRunning ? store.text("Stop") : store.text("Start")) {
            store.toggleRunning()
        }
        .keyboardShortcut("s", modifiers: [.control, .option, .shift])

        Button(store.text("Use Pointer")) {
            store.captureCurrentPointer()
        }

        Button(store.text("Add multi-point target")) {
            store.addScriptTargetFromPointer(showConfirmation: true)
        }

        Button(store.recorder.isRecording ? store.text("Stop Recording") : store.text("Record")) {
            store.toggleRecording()
        }

        Divider()

        Button(store.text("Show Window")) {
            openWindow(id: "main")
            NSApp.activate(ignoringOtherApps: true)
        }

        Button(store.text("Quit")) {
            NSApp.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
