import SwiftUI

struct ImageTargetsView: View {
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HeaderBlock(
                    title: store.text("Image targets"),
                    subtitle: store.text("A prepared workspace for visual triggers in permitted apps.")
                )

                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        Label(store.text("Template matching is intentionally not wired to hidden game automation."), systemImage: "eye.trianglebadge.exclamationmark")
                            .font(.headline)

                        Text(store.text("This app keeps visual automation transparent: add screenshots or target templates only for apps and workflows where automation is allowed. macOS screen capture also requires separate Screen Recording permission before live matching can run."))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)

                        HStack {
                            Button {
                            } label: {
                                Label(store.text("Add Template"), systemImage: "photo.badge.plus")
                            }
                            .disabled(true)

                            Button {
                            } label: {
                                Label(store.text("Test Match"), systemImage: "viewfinder.circle")
                            }
                            .disabled(true)
                        }
                    }
                    .padding(.vertical, 8)
                }

                GroupBox(store.text("Roadmap")) {
                    VStack(alignment: .leading, spacing: 10) {
                        RoadmapRow(icon: "camera.metering.matrix", title: store.text("Screen capture permission"), text: store.text("Guide users through macOS Screen Recording before reading pixels."))
                        RoadmapRow(icon: "rectangle.and.text.magnifyingglass", title: store.text("Template library"), text: store.text("Store named target images and match thresholds."))
                        RoadmapRow(icon: "checkmark.shield", title: store.text("Allowed-use guardrails"), text: store.text("Keep triggers visible, user-owned, and easy to stop."))
                    }
                    .padding(.vertical, 6)
                }
            }
            .padding(24)
            .frame(maxWidth: 820, alignment: .leading)
        }
    }
}

private struct RoadmapRow: View {
    let icon: String
    let title: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline)
                Text(text)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
