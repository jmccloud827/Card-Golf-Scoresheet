import SwiftUI

struct GridRule: View {
    var emphasized: Bool = false

    var body: some View {
        Rectangle()
            .fill(Color.secondary.opacity(emphasized ? 0.35 : 0.15))
            .frame(height: emphasized ? 1.5 : 1)
    }
}

struct GridColumnRule: View {
    var emphasized: Bool = false

    var body: some View {
        Rectangle()
            .fill(Color.secondary.opacity(emphasized ? 0.35 : 0.15))
            .frame(width: emphasized ? 1.5 : 1)
    }
}

#Preview {
    VStack(spacing: 20) {
        GridRule()
        GridRule(emphasized: true)
        HStack(spacing: 20) {
            GridColumnRule()
            GridColumnRule(emphasized: true)
        }
        .frame(height: 40)
    }
    .padding()
}
