import CoreGraphics
import GoCore
import UIKit

extension BoardPhotoRecognizer {
    static func autoDetectAndRecognize(
        image: UIImage,
        preferredBoardSize: BoardSize? = nil
    ) -> (quad: BoardQuad, boardSize: BoardSize, board: GoBoard) {
        guard let cg = makeUprightCGImage(from: image, maxDimension: 1200) else {
            let fallback = preferredBoardSize ?? .standard
            return (.defaultCentered, fallback, GoBoard(size: fallback.rawValue))
        }
        return autoDetectAndRecognize(cgImage: cg, preferredBoardSize: preferredBoardSize)
    }

    static func recognize(image: UIImage, quad: BoardQuad, boardSize: BoardSize) -> GoBoard {
        guard let cg = makeUprightCGImage(from: image, maxDimension: 1200) else {
            return GoBoard(size: boardSize.rawValue)
        }
        return recognize(cgImage: cg, quad: quad, boardSize: boardSize)
    }

    static func compressedJPEGData(from image: UIImage, maxDimension: CGFloat = 1200, quality: CGFloat = 0.8) -> Data? {
        guard let cg = makeUprightCGImage(from: image, maxDimension: maxDimension) else {
            return image.jpegData(compressionQuality: quality)
        }
        return UIImage(cgImage: cg).jpegData(compressionQuality: quality)
    }

    private static func makeUprightCGImage(from image: UIImage, maxDimension: CGFloat) -> CGImage? {
        let size = image.size
        guard size.width > 0, size.height > 0 else { return nil }
        let scale = min(1.0, maxDimension / max(size.width, size.height))
        let w = max(1, Int((size.width * scale).rounded()))
        let h = max(1, Int((size.height * scale).rounded()))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = true
        format.preferredRange = .standard
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: format)
        let upright = renderer.image { _ in
            image.draw(in: CGRect(x: 0, y: 0, width: w, height: h))
        }
        return upright.cgImage
    }
}
