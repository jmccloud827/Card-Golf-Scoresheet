import Foundation

extension URL {
    /// A URL from a string literal (ERR-006).
    ///
    /// A bad literal is a programmer error, caught the first time the code runs,
    /// so this stops instead of returning an optional.
    init(static string: StaticString) {
        guard let url = URL(string: "\(string)") else {
            preconditionFailure("Invalid URL literal: \(string)")
        }
        self = url
    }
}
