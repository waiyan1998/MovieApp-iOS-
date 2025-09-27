//
//  MovieViewModel.swift
//  MovieApp(iOS)
//
//  Created by Wai Yan Pyae Sone  on 10/07/2025.
//


import Foundation
import Combine



enum MovieCategory  : String, CaseIterable {
    case nowPlaying = "Now Playing"
    case popular = "Popular"
    case upcoming =  "Upcoming"
}

final class MoviesViewModel: ObservableObject {
    @Published var movies: [Movie] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var currentPage: Int = 1
    @Published var totalPages: Int = 1
    var title : String = ""

    private var cancellables = Set<AnyCancellable>()

    init(_  category : MovieCategory ) {
        loadNowPlayingMovies(page: 1 , category)
        self.title = category.rawValue
    }

    func loadNowPlayingMovies(page: Int , _ type : MovieCategory = .nowPlaying ) {
        // Prevent multiple simultaneous calls or if already loading
        guard !isLoading else { return }
        if page > totalPages && totalPages != 1 { return } // Stop if no more pages

        isLoading = true
        errorMessage = nil // Clear previous errors
         
         let request = MovieRequest(type)
         let  queries = [
                    URLQueryItem(name: "language", value: "en-US"),
                    URLQueryItem(name: "page", value: "\(page)")
            ]
         
         NetworkManager.execute(request, with: queries , MovieResponse.self)
             .receive(on: DispatchQueue.main) // Ensure UI updates are on the main thread
                     .sink { [unowned self] completion in
                         self.isLoading = false
                         switch completion {
                         case .finished:
                             break
                         case .failure(let error):
                             self.errorMessage = error.localizedDescription
                             print("Error fetching movies: \(error)")
                         }
                     } receiveValue: { [unowned  self] response in
                         if page == 1 {
                             self.movies = response.results // Replace for first page
                         } else {
                             self.movies.append(contentsOf: response.results) // Append for subsequent pages
                         }
                         self.currentPage = response.page
                         self.totalPages = response.totalPages
                     }
                     .store(in: &cancellables)
         
    }

    func loadNextPage() {
        if !isLoading && currentPage < totalPages {
            loadNowPlayingMovies(page: currentPage + 1)
        }
    }
}


struct MovieRequest : APIRequest {
    
    init( _ category : MovieCategory ) {
        switch category {
        case .nowPlaying: self.path = Routes.Movie.now_playing
        case .upcoming: self.path = Routes.Movie.upcoming
        case .popular: self.path = Routes.Movie.popular
        }
    }
    
    var path: String
    
    var method: HTTPMethod { .GET }
    
    var headers: [String : String] { [ "Authorization" : "Bearer " + Routes.accessToken ] }
    
    var body: Data?
    
    
}


