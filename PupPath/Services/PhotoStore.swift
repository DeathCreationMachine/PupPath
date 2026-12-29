import Foundation
import UIKit

enum PhotoStore {
    static func save(_ image: UIImage, dogID: UUID) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.82) else { return nil }
        let name = "\(dogID.uuidString).jpg"
        let url = folder().appendingPathComponent(name)
        do {
            try FileManager.default.createDirectory(at: folder(), withIntermediateDirectories: true)
            try data.write(to: url, options: .atomic)
            return name
        } catch {
            return nil
        }
    }

    static func load(_ filename: String?) -> UIImage? {
        guard let filename else { return nil }
        let url = folder().appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    static func delete(_ filename: String?) {
        guard let filename else { return }
        let url = folder().appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: url)
    }

    private static func folder() -> URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("dog-photos", isDirectory: true)
    }
}
