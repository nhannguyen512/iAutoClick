import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        NavigationSplitView {
            SidebarView(selection: $store.selection)
        } detail: {
            DetailRouter()
                .environmentObject(store)
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Picker(store.text("Run mode"), selection: $store.runMode) {
                    ForEach(AutomationStore.RunMode.allCases) { mode in
                        Text(mode.title(language: store.appLanguage)).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 300)

                Button {
                    store.toggleRunning()
                } label: {
                    Label(store.isRunning ? store.text("Stop") : store.text("Start"), systemImage: store.isRunning ? "stop.fill" : "play.fill")
                }
                .buttonStyle(.borderedProminent)
                .tint(store.isRunning ? .red : .accentColor)
            }
        }
        .onAppear {
            store.startHotkeys()
        }
    }
}

private struct DetailRouter: View {
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        switch store.selection ?? .simple {
        case .simple:
            SimpleClickView()
        case .script:
            ScriptView()
        case .recorder:
            RecorderView()
        case .imageTargets:
            ImageTargetsView()
        case .permissions:
            PermissionGuideView()
        case .hotkeys:
            HotkeySettingsView()
        case .language:
            LanguageView()
        case .about:
            AboutView()
        }
    }
}
