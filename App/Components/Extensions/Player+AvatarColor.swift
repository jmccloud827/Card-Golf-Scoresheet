import SwiftUI

extension Player {
    var avatarColor: Color {
        AvatarColor(rawValue: avatarColorIndex)?.color ?? .gray
    }
}

extension Player.AvatarColor {
    var color: Color {
        Self.colors[self] ?? .gray
    }

    private static let colors: [Self: Color] = [
        .red: .red, .orange: .orange, .green: .green, .mint: .mint, .teal: .teal,
        .cyan: .cyan, .blue: .blue, .indigo: .indigo, .purple: .purple, .pink: .pink
    ]
}
