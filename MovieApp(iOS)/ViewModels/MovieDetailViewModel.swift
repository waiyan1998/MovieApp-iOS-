//
//  MovieDetailViewModel.swift
//  MovieApp(iOS)
//
//  Created by Wai Yan Pyae Sone  on 10/07/2025.
//

import Foundation
import Combine


final class MovieDetailViewModel: ObservableObject {
    @Published var movieDetail: MovieDetail?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

     func fetchMovieDetail(id: Int) {
        isLoading = true
        errorMessage = nil
         var request = MovieDetailRequest()
         request.path = request.path + "\(id)"
         let  queries = [
                    URLQueryItem(name: "language", value: "en-US")
                    
            ]
         print(request)
         
         NetworkManager.execute(request, with : queries , MovieDetail.self)
             .receive(on: RunLoop.main)
             .sink { [unowned self ] completion in
                 self.isLoading = false
                 
                 switch completion {
                 case .finished: break
                 case .failure(let error):
                     self.errorMessage = error.localizedDescription
                    print("Error fetching movie detail: \(error)")
                 }
                 
             } receiveValue: { [unowned self] detail in
                            self.movieDetail = detail
                 }
             .store(in: &cancellables)
         
         
        
    }
}



struct MovieDetailRequest: APIRequest {
    var path: String = Routes.Movie.detail
    
    var method: HTTPMethod = .GET
    
    var headers: [String : String] { [ "Authorization" : "Bearer " + Routes.accessToken ] }
    
    var body: Data?
    
}

