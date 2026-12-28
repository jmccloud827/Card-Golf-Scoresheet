@testable import Card_Golf_Scoresheet
import Testing
import UIKit

struct UIImageAvatarTests {
    private func image(width: CGFloat, height: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            UIColor.systemTeal.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    private func pixelSize(of data: Data?) throws -> CGSize {
        let decoded = try #require(data.flatMap(UIImage.init(data:)))
        return CGSize(width: decoded.size.width * decoded.scale, height: decoded.size.height * decoded.scale)
    }

    @Test
    func `a large photo is scaled down so its longest side is 512 pixels`() async throws {
        let data = await UIImage.avatarData(from: image(width: 4_000, height: 3_000))

        #expect(try pixelSize(of: data) == CGSize(width: 512, height: 384))
    }

    @Test
    func `a small photo is not enlarged`() async throws {
        let data = await UIImage.avatarData(from: image(width: 100, height: 100))

        #expect(try pixelSize(of: data) == CGSize(width: 100, height: 100))
    }
}
