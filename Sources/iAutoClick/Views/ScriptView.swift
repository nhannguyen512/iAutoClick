import SwiftUI

struct ScriptView: View {
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HeaderBlock(
                title: store.text("Multi-point script"),
                subtitle: store.text("Run ordered click points with per-step waits and click counts.")
            )

            HotkeyReferenceView(actions: [.toggleRunning, .capturePoint, .addMultiPoint])
            MouseBehaviorView()

            HStack {
                Button {
                    store.addScriptTargetFromCrosshair()
                } label: {
                    Label(store.text("Add Crosshair"), systemImage: "scope")
                }

                Toggle(store.text("Loop"), isOn: $store.loops)
                    .toggleStyle(.switch)
                    .padding(.leading, 8)

                Spacer()

                Button(role: .destructive) {
                    store.clearScriptTargets()
                } label: {
                    Label(store.text("Clear all"), systemImage: "trash")
                }
                .disabled(store.scriptTargets.isEmpty)
            }

            List {
                ForEach($store.scriptTargets) { $target in
                    ScriptTargetRow(target: $target)
                }
                .onDelete(perform: store.removeScriptTargets)
            }
            .listStyle(.inset)

            StatusStrip()
        }
        .padding(24)
    }
}

private struct ScriptTargetRow: View {
    @Binding var target: ClickTarget
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 14, verticalSpacing: 8) {
            GridRow {
                Toggle("", isOn: $target.isEnabled)
                    .labelsHidden()

                TextField(store.text("Name"), text: $target.name)
                    .textFieldStyle(.roundedBorder)
                    .frame(minWidth: 120)

                NumericField("X", value: $target.x)
                    .frame(width: 120)

                NumericField("Y", value: $target.y)
                    .frame(width: 120)

                Stepper(String(format: store.text("Clicks %d"), target.clickCount), value: $target.clickCount, in: 1...20)
                    .frame(width: 130)

                Stepper(String(format: store.text("Wait %d ms"), target.delayBeforeMilliseconds), value: $target.delayBeforeMilliseconds, in: 0...60_000, step: 100)
                    .frame(minWidth: 180)

                Button(role: .destructive) {
                    store.removeScriptTarget(id: target.id)
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
                .help(store.text("Delete point"))
            }
        }
        .padding(.vertical, 6)
    }
}
