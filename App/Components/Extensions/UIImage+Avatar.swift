import UIKit

extension UIImage {
    /// The longest side of a saved player photo, in pixels. Avatars are drawn at 75 points at most.
    nonisolated static let avatarMaxPixels: CGFloat = 512

    /// Decodes a picked photo and scales it down for `Player.picture`, away from the main actor (CONC-003).
    @concurrent
    static func avatarData(from data: Data) async -> Data? {
        UIImage(data: data)?.avatarData()
    }

    /// Scales a camera photo down for `Player.picture`, away from the main actor (CONC-003).
    @concurrent
    static func avatarData(from image: UIImage) async -> Data? {
        image.avatarData()
    }

    /// The image scaled down to `avatarMaxPixels` and encoded as JPEG, for `Player.picture`.
    ///
    /// A full camera photo is several megabytes; this keeps each player's photo around 50 KB.
    nonisolated func avatarData() -> Data? {
        let longestSide = max(size.width, size.height) * scale
        let ratio = min(1, Self.avatarMaxPixels / max(longestSide, 1))
        let target = CGSize(width: (size.width * scale * ratio).rounded(), height: (size.height * scale * ratio).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: target, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: target))
        }
        return resized.jpegData(compressionQuality: 0.8)
    }

    // swiftlint:disable:next legacy_objc_type - NSCache needs class keys, and it frees memory under pressure.
    private static let decoded = NSCache<NSData, UIImage>()

    /// Decodes a stored player photo once and reuses it, so lists don't decode it on every redraw (UI-013).
    static func avatar(from data: Data) -> UIImage? {
        let key = data as NSData // swiftlint:disable:this legacy_objc_type
        if let image = decoded.object(forKey: key) {
            return image
        }
        guard let image = UIImage(data: data) else {
            return nil
        }
        decoded.setObject(image, forKey: key)
        return image
    }
}
