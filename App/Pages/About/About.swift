import SFSafeSymbols
import SwiftUI

/// Version and Terms (REL-002, REL-003).
struct About: View {
    var body: some View {
        List {
            Section {
                LabeledContent("Version", value: Bundle.main.versionDescription)
            }

            Section("Legal") {
                Link(destination: .termsAndConditions) {
                    Label("Terms and Conditions", systemSymbol: .textDocument)
                }
            }
        }
        .navigationTitle("About")
    }
}

#Preview {
    NavigationStack {
        About()
    }
}
