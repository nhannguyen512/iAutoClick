import SwiftUI

struct HeaderBlock: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.largeTitle.weight(.semibold))
            Text(subtitle)
                .font(.title3)
                .foregroundStyle(.secondary)
        }
    }
}

struct PermissionBanner: View {
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: store.hasAccessibilityAccess ? "checkmark.shield" : "lock.shield")
                .foregroundStyle(store.hasAccessibilityAccess ? .green : .orange)
                .font(.title3)

            VStack(alignment: .leading, spacing: 2) {
                Text(store.hasAccessibilityAccess ? store.text("Accessibility access is enabled") : store.text("Accessibility access is required"))
                    .font(.headline)
                Text(store.hasAccessibilityAccess ? store.text("The click engine can post input events.") : store.text("macOS blocks automated input until you grant access."))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if !store.hasAccessibilityAccess {
                Button(store.text("Fix")) {
                    store.selection = .permissions
                    store.requestAccessibility()
                }
            }
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct StatusStrip: View {
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(store.isRunning ? .green : .secondary)
                .frame(width: 8, height: 8)

            Text(store.statusMessage)
                .foregroundStyle(.secondary)

            Spacer()

            Text(store.isRunning ? store.text("Running") : store.text("Idle"))
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 10)
    }
}

struct MouseBehaviorView: View {
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        GroupBox(store.text("Mouse behavior")) {
            Toggle(isOn: $store.returnsMouseToOriginalPosition) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(store.text("Return mouse after each click"))
                        .font(.headline)
                    Text(store.text("The app still uses the real cursor, but it moves it back to where it was before clicking."))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }
            .toggleStyle(.switch)
            .padding(.vertical, 6)
        }
        .frame(maxWidth: 780, alignment: .leading)
    }
}

struct HotkeyReferenceView: View {
    @EnvironmentObject private var store: AutomationStore
    let actions: [HotkeyAction]

    var body: some View {
        GroupBox(store.text("Global hotkeys")) {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(actions) { action in
                    HStack(alignment: .top, spacing: 14) {
                        KeyComboView(binding: store.hotkeyBinding(for: action))
                            .frame(width: 260, alignment: .leading)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(action.title(language: store.appLanguage))
                                .font(.headline)
                            Text(action.detail(language: store.appLanguage))
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(10)
                    .background(.background.opacity(0.42), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
            .padding(.vertical, 8)
        }
        .frame(maxWidth: 780, alignment: .leading)
    }
}

struct KeyComboView: View {
    let binding: HotkeyBinding

    var body: some View {
        HStack(spacing: 5) {
            ForEach(Array(binding.displayComponents.enumerated()), id: \.offset) { _, component in
                Text(component)
                    .font(.system(size: 12, weight: .semibold, design: .default))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .padding(.horizontal, 8)
                    .frame(height: 26)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            }
        }
    }
}

struct NumericField: View {
    let title: String
    @Binding var value: Double

    init(_ title: String, value: Binding<Double>) {
        self.title = title
        self._value = value
    }

    var body: some View {
        LabeledContent(title) {
            TextField(title, value: $value, format: .number.precision(.fractionLength(0)))
                .textFieldStyle(.roundedBorder)
                .font(.system(.body, design: .monospaced))
                .frame(width: 92)
        }
    }
}

struct CrosshairOverlay: View {
    let onUse: () -> Void
    let onClose: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(.secondary.opacity(0.45), lineWidth: 1)
                )

            CrosshairShape()
                .stroke(.red, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .padding(18)

            VStack {
                HStack {
                    Spacer()
                    Button {
                        onClose()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    onUse()
                } label: {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.green)
            }
            .padding(8)
        }
        .frame(width: 96, height: 96)
    }
}

struct CrosshairShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addEllipse(in: rect.insetBy(dx: rect.width * 0.28, dy: rect.height * 0.28))
        return path
    }
}
