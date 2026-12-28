import SwiftUI

/// Version, Terms and contact (REL-002, REL-003).
struct About: View {
    var body: some View {
        List {
            Section {
                LabeledContent("Version", value: Bundle.main.versionDescription)
            }

            Section("Legal") {
                Link(destination: .termsAndConditions) {
                    Label("Terms and Conditions", systemImage: "text.document")
                }
            }

            Section("Contact") {
                Link(destination: .contact) {
                    Label("Send Feedback", systemImage: "envelope")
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
