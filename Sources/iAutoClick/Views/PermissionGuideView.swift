import SwiftUI

struct PermissionGuideView: View {
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HeaderBlock(
                    title: store.text("macOS permissions"),
                    subtitle: store.text("Accessibility is required before macOS allows synthetic mouse and keyboard events.")
                )

                GroupBox {
                    VStack(alignment: .leading, spacing: 16) {
                        PermissionStep(number: 1, icon: "switch.2", title: store.text("Request Access"), text: store.text("Press the button below so macOS can show the Accessibility permission prompt."))
                        PermissionStep(number: 2, icon: "gearshape", title: store.text("Open System Settings"), text: store.text("Go to Privacy & Security > Accessibility, then enable iAutoClick."))
                        PermissionStep(number: 3, icon: "arrow.clockwise", title: store.text("Refresh"), text: store.text("Return here and refresh the status. If macOS keeps the old permission state cached, quit and reopen this app."))

                        HStack {
                            Button {
                                store.requestAccessibility()
                            } label: {
                                Label(store.text("Request Access"), systemImage: "lock.open")
                            }
                            .buttonStyle(.borderedProminent)

                            Button {
                                openAccessibilitySettings()
                            } label: {
                                Label(store.text("Open Settings"), systemImage: "gear")
                            }

                            Button {
                                store.refreshPermissions()
                            } label: {
                                Label(store.text("Refresh"), systemImage: "arrow.clockwise")
                            }

                            Button {
                                NSApp.terminate(nil)
                            } label: {
                                Label(store.text("Quit"), systemImage: "power")
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }

                PermissionBanner()
            }
            .padding(24)
            .frame(maxWidth: 820, alignment: .leading)
        }
    }

    private func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }
}

private struct PermissionStep: View {
    let number: Int
    let icon: String
    let title: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(.quaternary)
                Image(systemName: icon)
                    .foregroundStyle(.secondary)
            }
            .frame(width: 42, height: 42)

            VStack(alignment: .leading, spacing: 4) {
                Text("\(number). \(title)")
                    .font(.headline)
                Text(text)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
