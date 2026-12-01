import Foundation
import ImageIO
import UniformTypeIdentifiers

enum ReceiptStore {
    static func prepareImage(_ data: Data) throws -> Data {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: 2200
              ] as CFDictionary) else { throw ReceiptError.invalidImage }
        let result = NSMutableData()
        guard let encoder = CGImageDestinationCreateWithData(result, UTType.jpeg.identifier as CFString, 1, nil) else {
            throw ReceiptError.invalidImage
        }
        CGImageDestinationAddImage(encoder, image, [kCGImageDestinationLossyCompressionQuality: 0.85] as CFDictionary)
        guard CGImageDestinationFinalize(encoder) else { throw ReceiptError.invalidImage }
        return result as Data
    }

    static func save(_ data: Data) throws -> UUID {
        let id = UUID()
        let url = try file(id)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        return id
    }

    static func image(_ id: UUID) -> CGImage? {
        guard let url = try? file(id),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }

    static func remove(_ id: UUID) {
        if let url = try? file(id) {
            try? FileManager.default.removeItem(at: url)
        }
    }

    private static func file(_ id: UUID) throws -> URL {
        try FileManager.default.url(for: .applicationSupportDirectory,
                                    in: .userDomainMask, appropriateFor: nil, create: true)
            .appendingPathComponent("Receipts", isDirectory: true)
            .appendingPathComponent(id.uuidString + ".jpg")
    }

    enum ReceiptError: Error { case invalidImage }
}
