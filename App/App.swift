import SFSafeSymbols
import SwiftData
import SwiftUI

@main
struct App: SwiftUI.App {
    @State private var store = Store()

    var body: some Scene {
        WindowGroup {
            switch store.state {
            case let .opened(container):
                CardsList()
                    .modelContainer(container)

            case let .failed(error):
                StoreError(error: error) {
                    store.open()
                }
            }
        }
    }
}

/// App Icon
#Preview {
    Image(systemSymbol: .suitSpadeFill)
        .resizable()
        .aspectRatio(contentMode: .fit)
        .foregroundStyle(.white)
        .frame(width: 250, height: 250)
        .padding()
        .padding()
        .padding(44)
        .background(.accent.gradient)
}
