import Foundation

// TODO: Before the next release, publish a Card Golf privacy policy and point `privacyPolicy` at it.
// The Docs repo's "Privacy Policy.pdf" describes Hyrule Companion, so it can't be linked from here (REL-002).
extension URL {
    /// Card Golf's own privacy policy, in the Docs repo.
    static let privacyPolicy = URL(static: "https://github.com/jmccloud827/Docs/blob/main/Card%20Golf%20Privacy%20Policy.pdf")

    /// Published from the Docs repo (REL-002).
    static let termsAndConditions = URL(static: "https://github.com/jmccloud827/Docs/blob/main/Terms%20and%20Conditions.pdf")

    // TODO: Replace with the support address for Card Golf before the next release (REL-003).
    static let contact = URL(static: "mailto:support@example.com")
}
