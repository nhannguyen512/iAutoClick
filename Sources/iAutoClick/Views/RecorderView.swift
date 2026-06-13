import SwiftUI

struct RecorderView: View {
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        RecorderContent(recorder: store.recorder)
            .environmentObject(store)
    }
}

private struct RecorderContent: View {
    @ObservedObject var recorder: MacroRecorder
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HeaderBlock(
                title: store.text("Recorder"),
                subtitle: store.text("Capture global clicks and key presses, then replay them with the same timing.")
            )

            PermissionBanner()
            HotkeyReferenceView(actions: [.toggleRunning, .toggleRecording])
            MouseBehaviorView()

            HStack {
                Button {
                    store.toggleRecording()
                } label: {
                    Label(recorder.isRecording ? store.text("Stop Recording") : store.text("Record"), systemImage: recorder.isRecording ? "stop.circle.fill" : "record.circle")
                }
                .buttonStyle(.borderedProminent)
                .tint(recorder.isRecording ? .red : .accentColor)

                Button {
                    recorder.clear()
                } label: {
                    Label(store.text("Clear"), systemImage: "trash")
                }
                .disabled(recorder.steps.isEmpty)

                Toggle(store.text("Loop replay"), isOn: $store.loops)
                    .toggleStyle(.switch)
                    .padding(.leading, 8)

                Spacer()
            }

            List(recorder.steps) { step in
                HStack(spacing: 14) {
                    Image(systemName: icon(for: step.kind))
                        .foregroundStyle(.secondary)
                        .frame(width: 18)

                    Text(step.label(language: store.appLanguage))
                        .frame(width: 90, alignment: .leading)

                    Text("\(step.elapsedMilliseconds) ms")
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .frame(width: 90, alignment: .leading)

                    Text("\(Int(step.x)), \(Int(step.y))")
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.secondary)

                    Spacer()
                }
                .padding(.vertical, 4)
            }
            .listStyle(.inset)

            StatusStrip()
        }
        .padding(24)
    }

    private func icon(for kind: MacroStep.Kind) -> String {
        switch kind {
        case .leftClick: "cursorarrow.click"
        case .rightClick: "cursorarrow.click.badge.clock"
        case .keyDown: "keyboard"
        }
    }
}
