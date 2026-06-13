import SwiftUI

struct AboutView: View {
    @EnvironmentObject private var store: AutomationStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HeaderBlock(
                    title: store.text("About iAutoClick"),
                    subtitle: store.text("Application and author information.")
                )

                GroupBox {
                    HStack(alignment: .center, spacing: 18) {
                        Image(nsImage: NSApp.applicationIconImage)
                            .resizable()
                            .frame(width: 88, height: 88)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                        VStack(alignment: .leading, spacing: 8) {
                            Text("iAutoClick")
                                .font(.system(.title, design: .default).weight(.semibold))

                            LabeledContent(store.text("Author")) {
                                Text("Nguyễn Thiện Nhân")
                            }

                            LabeledContent(store.text("Phone")) {
                                Text("0909744117")
                                    .textSelection(.enabled)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .padding(24)
            .frame(maxWidth: 820, alignment: .leading)
        }
    }
}
