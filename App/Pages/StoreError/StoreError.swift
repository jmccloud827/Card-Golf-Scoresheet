import SFSafeSymbols
import SwiftUI

/// Shown in place of the app when the data store can't be opened (DATA-004).
struct StoreError: View {
    let error: any Error
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Couldn't Open Your Cards", systemSymbol: .exclamationmarkTriangle)
        } description: {
            Text("Your cards haven't been changed. Free up some storage, then try again.\n\n\(error.localizedDescription)")
        } actions: {
            Button("Try Again", action: retry)
                .buttonStyle(.borderedProminent)
        }
    }
}

#Preview {
    StoreError(error: CocoaError(.fileWriteOutOfSpace)) {}
}
