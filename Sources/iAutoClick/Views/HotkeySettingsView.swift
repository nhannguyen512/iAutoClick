import SwiftUI

struct HotkeySettingsView: View {
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HeaderBlock(
                    title: store.text("Hotkeys"),
                    subtitle: store.text("Customize shortcuts that work while another app is focused.")
                )

                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(HotkeyAction.allCases) { action in
                            HotkeyEditorRow(action: action)
                                .environmentObject(store)
                        }
                    }
                    .padding(.vertical, 8)
                }

                HStack {
                    Button {
                        store.resetHotkeys()
                    } label: {
                        Label(store.text("Reset defaults"), systemImage: "arrow.counterclockwise")
                    }

                    if store.pendingHotkeyAction != nil {
                        Button {
                            store.cancelEditingHotkey()
                        } label: {
                            Label(store.text("Cancel"), systemImage: "xmark")
                        }
                    }
                }

                Text(store.text("Tip: avoid macOS system shortcuts such as Command-Space or Option-Command-Space. Control-Option-Shift combos are less likely to collide."))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(24)
            .frame(maxWidth: 880, alignment: .leading)
        }
    }
}

private struct HotkeyEditorRow: View {
    @EnvironmentObject private var store: AutomationStore
    let action: HotkeyAction

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(action.title(language: store.appLanguage))
                    .font(.headline)

                Text(action.detail(language: store.appLanguage))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 16)

            if store.pendingHotkeyAction == action {
                Text(store.text("Press shortcut..."))
                    .font(.system(.body, design: .default).weight(.semibold))
                    .frame(width: 220, alignment: .center)
                    .padding(.vertical, 8)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            } else {
                KeyComboView(binding: store.hotkeyBinding(for: action))
                    .frame(width: 220, alignment: .leading)
            }

            Button {
                store.beginEditingHotkey(action)
            } label: {
                Label(store.text("Change"), systemImage: "keyboard")
            }
            .frame(width: 112, alignment: .trailing)
        }
        .padding(12)
        .background(.background.opacity(0.42), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}
