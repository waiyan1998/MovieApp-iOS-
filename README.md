# 🎬 MovieApp (iOS)

> A native iOS movie browsing app built with **SwiftUI**, **MVVM architecture**, **Combine**, and the **TMDB API**.

[![Swift](https://img.shields.io/badge/Swift-6.0-F05138?logo=swift&logoColor=white)](https://swift.org/)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-Declarative_UI-007AFF?logo=apple&logoColor=white)](https://developer.apple.com/xcode/swiftui/)
[![iOS](https://img.shields.io/badge/iOS-18.6+-000000?logo=apple&logoColor=white)](https://developer.apple.com/ios/)
[![Architecture](https://img.shields.io/badge/Architecture-MVVM-orange)](https://developer.apple.com/documentation/swiftui/model-data)

---

## 🏗️ Architecture

The app follows the **MVVM (Model-View-ViewModel)** pattern with a clean separation of concerns across well-defined layers:

```
┌──────────────────────────────────────────────────────────────┐
│                         UI LAYER (Views)                     │
│  ┌──────────────┐  ┌────────────────┐  ┌──────────────────┐ │
│  │  MainView    │  │ MoviesListView │  │ MovieDetailView  │ │
│  │ (TabView +   │  │ (List +        │  │ (ScrollView +    │ │
│  │  Navigation) │  │  MovieCard)    │  │  Backdrop Image) │ │
│  └──────┬───────┘  └───────┬────────┘  └────────┬─────────┘ │
│         │                  │                     │           │
│         ▼                  ▼                     ▼           │
│  ┌──────────────────────────────────────────────────────┐    │
│  │  CachedAsyncImage (Custom NSCache-backed loader)     │    │
│  └──────────────────────────────────────────────────────┘    │
│  ┌──────────────────────────────────────────────────────┐    │
│  │             NavigationView / NavigationLink           │    │
│  │          MoviesListView → MovieDetailView(id)        │    │
│  └─────────────────────────┬────────────────────────────┘    │
└────────────────────────────┼─────────────────────────────────┘
                             │ @Published (observe)
┌────────────────────────────┼─────────────────────────────────┐
│                    VIEWMODEL LAYER                            │
│  ┌─────────────────────────┴────────────────────────────┐    │
│  │  MoviesViewModel              MovieDetailViewModel   │    │
│  │  • movies: [Movie]            • movieDetail          │    │
│  │  • isLoading                  • isLoading            │    │
│  │  • errorMessage               • errorMessage         │    │
│  │  • currentPage / totalPages   • fetchMovieDetail(id) │    │
│  │  • category-based fetch       │                      │    │
│  │  • pagination (loadNextPage)  │                      │    │
│  └─────────────────────────┬────────────────────────────┘    │
└────────────────────────────┼─────────────────────────────────┘
                             │ Combine (AnyPublisher)
┌────────────────────────────┼─────────────────────────────────┐
│                       DATA LAYER                             │
│  ┌─────────────────────────┴────────────────────────────┐    │
│  │             NetworkManager (Static Methods)           │    │
│  │  • URLSession + Combine dataTaskPublisher             │    │
│  │  • Generic execute<T: Codable>() → AnyPublisher       │    │
│  │  • Error mapping → NetworkError enum                  │    │
│  └─────────────────────────┬────────────────────────────┘    │
│  ┌─────────────────────────┴────────────────────────────┐    │
│  │             APIRequest Protocol                       │    │
│  │  • path: String                                       │    │
│  │  • method: HTTPMethod                                 │    │
│  │  • headers: [String: String]                          │    │
│  │  • body: Data?                                        │    │
│  └─────────────────────────┬────────────────────────────┘    │
│  ┌─────────────────────────┴────────────────────────────┐    │
│  │              Routes (Static Constants)                │    │
│  │  GET /movie/now_playing                               │    │
│  │  GET /movie/popular                                   │    │
│  │  GET /movie/upcoming                                  │    │
│  │  GET /movie/{movie_id}                                │    │
│  └─────────────────────────┬────────────────────────────┘    │
│  ┌─────────────────────────┴────────────────────────────┐    │
│  │              Models (Codable Structs)                  │    │
│  │  Movie · MovieDetail · MovieResponse                  │    │
│  │  Genre · ProductionCompany · SpokenLanguage           │    │
│  │  MovieCollection · ProductionCountry                  │    │
│  └──────────────────────────────────────────────────────┘    │
└──────────────────────────────────────────────────────────────┘
                             │
                             ▼
                   ┌───────────────────┐
                   │    TMDB API v3    │
                   │  themoviedb.org   │
                   └───────────────────┘
```

### Data Flow

```
User Action → SwiftUI View → ViewModel → NetworkManager → TMDB Server
                                                              │
User sees ← View redraws ← @Published emit ← Response  ◄────┘
```

1. **User** interacts with the UI (scroll, tap, switch tab)
2. **SwiftUI View** triggers a ViewModel method (via `onAppear` or user gesture)
3. **ViewModel** calls `NetworkManager.execute()` which returns a Combine `AnyPublisher`
4. **NetworkManager** creates a `URLRequest`, fires it via `URLSession.dataTaskPublisher`, validates the HTTP response, and decodes JSON using `JSONDecoder`
5. **ViewModel** receives the decoded data via `.sink()` and updates its `@Published` properties
6. **SwiftUI** automatically re-renders the view in response to the state change

---

## 🛠️ Tech Stack

### Core

| Technology | Version | Purpose |
|:---|:---:|:---|
| **Swift** | 6.0 | Primary language with strict concurrency |
| **SwiftUI** | Latest | Declarative UI framework |
| **Combine** | Built-in | Reactive stream processing for async data |
| **iOS Deployment Target** | 18.6+ | Minimum supported iOS version |

### Networking

| Technology | Details | Purpose |
|:---|:---:|:---|
| **URLSession** | Built-in | Native HTTP networking engine |
| **Combine dataTaskPublisher** | Built-in | Reactive wrapper for network calls |
| **JSONDecoder** | Built-in | JSON → Swift `Codable` struct deserialization |
| **APIRequest Protocol** | Custom | Type-safe, protocol-oriented API request definition |

### State Management

| Technology | Details | Purpose |
|:---|:---:|:---|
| **@Published** | ObservableObject | Reactive property wrappers for state emission |
| **@StateObject** | View ownership | ViewModel lifecycle tied to View |
| **@State** | Local state | View-local mutable state |
| **ObservableObject** | Protocol | ViewModel conforms to publish state changes |
| **AnyCancellable** | Combine | Subscription lifecycle management |

### Image Loading

| Technology | Details | Purpose |
|:---|:---:|:---|
| **CachedAsyncImage** | Custom component | `NSCache`-backed async image loader mimicking `AsyncImage` API |
| **NSCache\<NSURL, UIImage\>** | Foundation | In-memory image caching with automatic eviction |

### Build & Tools

| Technology | Details |
|:---|:---|
| **Xcode** | Latest compatible version |
| **Swift** | 6.0 (strict concurrency) |
| **Min Deployment Target** | iOS 18.6 |
| **Compile Target** | iOS 26.0 |
| **No External Dependencies** | Pure Apple frameworks only |

---

## 📂 Project Structure

```
MovieApp(iOS)/
│
├── MovieApp_iOS_App.swift          # @main entry point → launches MainView
│
├── Models/
│   ├── Movie.swift                 # Movie list model (Codable, Identifiable)
│   │                               #   + MovieResponse (paginated API wrapper)
│   └── MovieDetail.swift           # Full movie detail model
│                                   #   + Genre, ProductionCompany, ProductionCountry
│                                   #   + SpokenLanguage, MovieCollection
│
├── Network/
│   ├── NetworkManager.swift        # Generic Combine-based HTTP client
│   │                               #   + APIRequest / AuthAPIRequest protocols
│   │                               #   + HTTPMethod enum
│   │                               #   + NetworkError enum
│   └── Routes.swift                # Static API endpoint URLs + access token
│
├── ViewModels/
│   ├── MovieViewModel.swift        # Movies list VM: category fetch + pagination
│   │                               #   + MovieCategory enum (nowPlaying/popular/upcoming)
│   │                               #   + MovieRequest (APIRequest conformance)
│   └── MovieDetailViewModel.swift  # Detail VM: fetch single movie by ID
│                                   #   + MovieDetailRequest (APIRequest conformance)
│
├── UI/
│   ├── MainView.swift              # Root view: TabView + NavigationView
│   ├── MoviesListView.swift        # Movie list + MovieCardView (NavigationLink)
│   ├── MovieDetailView.swift       # Full detail screen (backdrop, genres, overview)
│   └── CachedAsyncImage.swift      # Custom NSCache-backed async image component
│
└── Assets.xcassets/                # App icons, colors, and image assets
```

---

## ✨ Features

| Feature | Implementation |
|:---|:---|
| **Tabbed Browsing** | `TabView` with `sidebarAdaptable` style for category switching |
| **Movie Categories** | Now Playing · Popular · Upcoming (enum-driven via `MovieCategory`) |
| **Infinite Scroll** | Pagination triggered when last item appears via `.onAppear` |
| **Detail Screen** | Backdrop image, tagline, genres, ratings, production companies, budget/revenue |
| **Loading States** | `ProgressView` for initial load and pagination loading |
| **Error Handling** | Error message display with retry button |
| **Navigation** | `NavigationView` + `NavigationLink` from list to detail |
| **Image Caching** | Custom `CachedAsyncImage` with `NSCache` for in-memory caching |
| **No Third-Party Deps** | Built entirely with Apple's native frameworks |

---

## 🔑 Key Design Decisions

### Protocol-Oriented Networking
The networking layer uses a custom `APIRequest` protocol that all request types conform to:
```swift
protocol APIRequest {
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var body: Data? { get }
}
```
This allows type-safe, composable API requests without any external dependencies.

### Generic Network Execution
`NetworkManager.execute<T: Codable>()` is a static, generic method that:
- Accepts any `APIRequest` + optional query parameters
- Returns `AnyPublisher<T, NetworkError>` (Combine)
- Handles URL construction, HTTP validation, JSON decoding, and error mapping in one pipeline

### Custom Image Caching
Instead of using third-party libraries like Kingfisher or SDWebImage, the app implements a custom `CachedAsyncImage` view that:
- Mirrors Apple's `AsyncImage` API (`AsyncImagePhase`-based)
- Uses `NSCache<NSURL, UIImage>` for automatic memory-managed caching
- Loads images asynchronously via `URLSession`

### Combine-Based Reactive Pipeline
The entire data flow — from network request to UI update — uses Apple's **Combine** framework:
```
URLSession.dataTaskPublisher → tryMap → decode → mapError → sink → @Published
```

---

## 🚀 Getting Started

### Prerequisites

- **Xcode 16+** (Swift 6.0 support required)
- **iOS 18.6+** device or simulator
- TMDB API access token ([get one here](https://www.themoviedb.org/settings/api))

### Run

```bash
# 1. Clone
git clone https://github.com/waiyan1998/MovieApp-iOS-.git
cd MovieApp-iOS-

# 2. Open in Xcode
open "MovieApp(iOS).xcodeproj"

# 3. Select a simulator or device → Run ▶️ (Cmd + R)
```

### API Setup

The TMDB Bearer token is configured in [`Routes.swift`](MovieApp(iOS)/Network/Routes.swift). To use your own:

```swift
// Routes.swift
static let accessToken = "YOUR_TMDB_ACCESS_TOKEN"
```

---

## 📄 License

Open source for personal and educational use.

## 🙏 Acknowledgements

- [TMDB API](https://www.themoviedb.org/documentation/api) — Movie data & images
- [SwiftUI](https://developer.apple.com/xcode/swiftui/) — Declarative UI framework
- [Combine](https://developer.apple.com/documentation/combine) — Reactive programming framework
