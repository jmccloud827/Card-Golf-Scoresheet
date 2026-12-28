import SwiftData
import SwiftUI

struct PlayerImage: View {
    let player: Player

    var body: some View {
        Group {
            if let photoData = player.picture,
               let uiImage = UIImage.avatar(from: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                GeometryReader { geometry in
                    ZStack {
                        Circle()
                            .fill(player.avatarColor.gradient)

                        Text(player.avatarEmoji)
                            .font(.system(size: geometry.size.width * 0.55)) // swiftlint:disable:this fixed_font_size - the emoji fills the avatar, so it follows its size
                            .minimumScaleFactor(0.5)
                    }
                }
            }
        }
        .clipShape(Circle())
        .accessibilityElement()
        .accessibilityLabel(player.name)
        .accessibilityAddTraits(.isImage)
    }
}

#Preview {
    PlayerImage(player: .example1)
}
