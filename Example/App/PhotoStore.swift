import Observation
import SwiftUI

/// Landscapes from Lorem Picsum, loaded once when the app starts.
@MainActor
@Observable
final class PhotoStore {
    private(set) var photos: [Image] = []

    private static let ids = [1018, 1015, 1036, 1039, 1016, 1043, 29, 28, 10, 15, 1022, 16, 1044, 11]

    func load() async {
        guard photos.isEmpty else { return }
        let loaded = await withTaskGroup(of: (Int, UIImage?).self) { group in
            for (index, id) in Self.ids.enumerated() {
                group.addTask { (index, await Self.photo(id)) }
            }
            var loaded: [Int: UIImage] = [:]
            for await (index, photo) in group { loaded[index] = photo }
            return loaded
        }
        photos = loaded.sorted { $0.key < $1.key }.map { Image(uiImage: $0.value) }
    }

    private nonisolated static func photo(_ id: Int) async -> UIImage? {
        guard
            let url = URL(string: "https://picsum.photos/id/\(id)/1600/900"),
            let (data, response) = try? await URLSession.shared.data(from: url),
            (response as? HTTPURLResponse)?.statusCode == 200,
            let photo = UIImage(data: data)
        else { return nil }
        return await photo.byPreparingForDisplay()
    }
}
