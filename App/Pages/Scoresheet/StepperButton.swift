import SFSafeSymbols
import SwiftUI

/// A + or − button that repeats while held. VoiceOver reads it as `label`.
struct StepperButton: View {
    let label: String
    let symbol: SFSymbol
    var tint: Color = .primary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(label, systemSymbol: symbol)
                .labelStyle(.iconOnly)
                .font(.title2)
                .foregroundStyle(tint)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
    }
}

#Preview {
    HStack(spacing: 30) {
        StepperButton(label: "Lower Score", symbol: .minusCircleFill, tint: .secondary) {}
        StepperButton(label: "Raise Score", symbol: .plusCircleFill, tint: .accentColor) {}
    }
}
