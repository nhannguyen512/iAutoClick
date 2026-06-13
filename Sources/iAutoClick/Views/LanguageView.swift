import SwiftUI

struct LanguageView: View {
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HeaderBlock(
                    title: store.text("App language"),
                    subtitle: store.text("Choose how iAutoClick labels menus, buttons, and guidance screens.")
                )

                GroupBox(store.text("Display language")) {
                    VStack(alignment: .leading, spacing: 14) {
                        Picker(store.text("Display language"), selection: $store.appLanguage) {
                            ForEach(AppLanguage.allCases) { language in
                                Text(language.displayName(in: store.appLanguage))
                                    .tag(language)
                            }
                        }
                        .pickerStyle(.segmented)
                        .frame(maxWidth: 360)

                        HStack(spacing: 10) {
                            Image(systemName: "globe")
                                .foregroundStyle(.secondary)

                            Text(store.text("Changes apply immediately."))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }

                GroupBox(store.text("Preview")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(store.text("Start Automation"), systemImage: "play.fill")
                        Label(store.text("Multi-point script"), systemImage: "point.3.connected.trianglepath.dotted")
                        Label(store.text("Accessibility access is required"), systemImage: "lock.shield")
                    }
                    .padding(.vertical, 8)
                }
            }
            .padding(24)
            .frame(maxWidth: 820, alignment: .leading)
        }
    }
}
