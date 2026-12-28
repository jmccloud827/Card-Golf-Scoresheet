import SwiftUI

extension View {
    /// Rounded, elevated card chrome shared by the grid and by-hole score surfaces.
    func scoreCardStyle(borderOpacity: Double = 0.2, shadowOpacity: Double = 0.08, shadowRadius: CGFloat = 10, shadowY: CGFloat = 4) -> some View {
        background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(Color.secondary.opacity(borderOpacity), lineWidth: 1)
            }
            .shadow(color: .black.opacity(shadowOpacity), radius: shadowRadius, y: shadowY)
    }
}
