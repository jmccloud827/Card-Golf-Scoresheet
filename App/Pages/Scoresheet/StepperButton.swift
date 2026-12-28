import SFSafeSymbols
import SwiftUI

/// A + or − control that repeats while held. VoiceOver sees it as a button named `label`.
struct StepperButton: View {
    let label: String
    let symbol: SFSymbol
    var tint: Color = .primary
    let action: () -> Void

    @State private var repeatTask: Task<Void, Never>?
    @State private var didRepeat = false
    @State private var isPressed = false

    var body: some View {
        Image(systemSymbol: symbol)
            .font(.title2)
            .foregroundStyle(tint)
            .opacity(isPressed ? 0.4 : 1)
            .animation(.easeOut(duration: 0.15), value: isPressed)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    guard repeatTask == nil else {
                        return
                    }
                    isPressed = true
                    didRepeat = false
                    startRepeating()
                }
                .onEnded { _ in
                    isPressed = false
                    stopRepeating()
                    if !didRepeat {
                        action()
                    }
                })
            .accessibilityLabel(label)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction {
                action()
            }
    }

    private func startRepeating() {
        repeatTask = Task {
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled else {
                return
            }
            while !Task.isCancelled {
                didRepeat = true
                action()
                try? await Task.sleep(for: .milliseconds(100))
            }
        }
    }

    private func stopRepeating() {
        repeatTask?.cancel()
        repeatTask = nil
    }
}

#Preview {
    HStack(spacing: 30) {
        StepperButton(label: "Lower Score", symbol: .minusCircleFill, tint: .secondary) {}
        StepperButton(label: "Raise Score", symbol: .plusCircleFill, tint: .accentColor) {}
    }
}
