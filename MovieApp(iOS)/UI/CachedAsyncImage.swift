// Create a new SwiftUI view that caches images in memory using NSCache. This should mimic AsyncImage's API for basic use cases.
import SwiftUI



struct CachedAsyncImage<Content: View>: View {
    private let url: URL?
    private let scale: CGFloat
    private let transaction: Transaction
    private let content: (AsyncImagePhase) -> Content

    init(
        url: URL?,
        scale: CGFloat = 1.0,
        transaction: Transaction = Transaction(),
        @ViewBuilder content: @escaping (AsyncImagePhase) -> Content
    ) {
        self.url = url
        self.scale = scale
        self.transaction = transaction
        self.content = content
    }

    var body: some View {
        if let url = url {
            CachedImageLoaderView(url: url, scale: scale, transaction: transaction, content: content)
        } else {
            content(.empty)
        }
    }
}

private struct CachedImageLoaderView<Content: View>: View {
    let url: URL
    let scale: CGFloat
    private let ImageCache = NSCache<NSURL, UIImage>()
    let transaction: Transaction
    let content: (AsyncImagePhase) -> Content
    @State private var phase = AsyncImagePhase.empty

    var body: some View {
        content(phase)
            .task(id: url) {
                await load()
            }
    }

    private func cachedImage(for url: URL) -> UIImage? {
        ImageCache.object(forKey: url as NSURL)
    }

    private func cache(image: UIImage, for url: URL) {
        ImageCache.setObject(image, forKey: url as NSURL)
    }

    private func loadImage(url: URL) async -> UIImage? {
        if let cached = cachedImage(for: url) {
            return cached
        }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let image = UIImage(data: data) {
                cache(image: image, for: url)
                return image
            }
        } catch {
            return nil
        }
        return nil
    }

    @MainActor
    private func load() async {
        phase = .empty
        if let image = cachedImage(for: url) {
            phase = .success(Image(uiImage: image))
            return
        }
        do {
            if let image = await loadImage(url: url) {
                phase = .success(Image(uiImage: image))
            } else {
                phase = .failure(NSError(domain: "ImageLoad", code: 0, userInfo: nil))
            }
        }
    }
}
