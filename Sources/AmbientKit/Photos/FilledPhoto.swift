import SwiftUI

/// A picture that fills its space and is cut off where it doesn't fit.
public struct FilledPhoto: View {
    private let image: Image

    public init(_ image: Image) {
        self.image = image
    }

    public var body: some View {
        // The size comes from the space, not from the picture.
        Color.clear
            .overlay {
                image
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
    }
}
