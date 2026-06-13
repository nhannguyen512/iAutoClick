import SwiftUI

struct SidebarView: View {
    @Binding var selection: AppSection?
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        List(selection: $selection) {
            Section(store.text("Modes")) {
                ForEach(AppSection.allCases) { section in
                    HStack(spacing: 12) {
                        Image(systemName: section.systemImage)
                            .foregroundStyle(.secondary)
                            .font(.system(size: 15, weight: .medium, design: .default))
                            .frame(width: 20)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(section.title(language: store.appLanguage))
                                .font(.system(size: 14, weight: .semibold, design: .default))
                                .lineLimit(1)

                            Text(section.subtitle(language: store.appLanguage))
                                .font(.system(size: 12, weight: .regular, design: .default))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                    .padding(.vertical, 4)
                    .tag(section)
                }
            }
        }
        .navigationTitle("iAutoClick")
        .listStyle(.sidebar)
        .font(.system(.body, design: .default))
    }
}
