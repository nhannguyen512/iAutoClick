import SwiftUI

struct SimpleClickView: View {
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HeaderBlock(
                    title: store.text("Simple click"),
                    subtitle: store.text("One target, one interval, with an easy pointer picker.")
                )

                PermissionBanner()
                HotkeyReferenceView(actions: [.toggleRunning, .capturePoint])
                MouseBehaviorView()

                HStack(alignment: .top, spacing: 18) {
                    GroupBox(store.text("Target")) {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                NumericField("X", value: $store.simpleTarget.x)
                                NumericField("Y", value: $store.simpleTarget.y)
                            }

                            HStack {
                                Button {
                                    store.captureCurrentPointer()
                                } label: {
                                    Label(store.text("Use Pointer"), systemImage: "location.viewfinder")
                                }

                                Button {
                                    store.showCrosshairPickerForSimpleTarget()
                                } label: {
                                    Label(store.text("Crosshair"), systemImage: "scope")
                                }
                            }
                        }
                        .padding(.top, 8)
                    }

                    GroupBox(store.text("Speed")) {
                        VStack(alignment: .leading, spacing: 14) {
                            Slider(
                                value: Binding(
                                    get: { Double(store.intervalMilliseconds) },
                                    set: { store.intervalMilliseconds = Int($0) }
                                ),
                                in: 50...3000,
                                step: 25
                            )

                            HStack {
                                Stepper(store.text("Interval"), value: $store.intervalMilliseconds, in: 50...3000, step: 25)
                                Spacer()
                                Text("\(store.intervalMilliseconds) ms")
                                    .font(.system(.body, design: .monospaced))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.top, 8)
                    }
                }

                StatusStrip()
            }
            .padding(24)
            .frame(maxWidth: 860, alignment: .leading)
        }
    }
}
