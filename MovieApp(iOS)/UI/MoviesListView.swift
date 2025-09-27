//
//  MoviesListView.swift
//  MovieApp(iOS)
//
//  Created by Wai Yan Pyae Sone  on 10/07/2025.
//

import SwiftUI


struct MoviesListView: View {
    
    @StateObject  var viewModel : MoviesViewModel
    
   
    
    var body: some View {
        
        if viewModel.errorMessage != nil {
            VStack {
                Text("Error: \(viewModel.errorMessage!)")
                    .foregroundColor(.red)
                    .padding()
                
                Button("Retry") {
                    viewModel.loadNowPlayingMovies(page: 1)
                }
            }
            
        } else if viewModel.movies.isEmpty && viewModel.isLoading {
            ProgressView("Loading initial movies...")
                .padding()
            
        } else if viewModel.movies.isEmpty && !viewModel.isLoading {
            Text("No movies found.")
                .foregroundColor(.gray)
                .listRowSeparator(.hidden)
            
        } else {
            List {
                ForEach(viewModel.movies) { movie in
                    MovieCardView(movie: movie)
                        .clipped()
                        .cornerRadius(10)
                        .listRowBackground(
                            RoundedRectangle(cornerRadius: 15, style: .continuous)
                                .fill(Color.gray.opacity(0.1))
                                .padding()
                        )
                        
                        .listRowSeparator(.hidden)
                        .onAppear {
                            if movie == viewModel.movies.last {
                                viewModel.loadNextPage()
                            }
                        }
                }
            }
            .listStyle(.plain)
        
            if viewModel.isLoading && viewModel.currentPage < viewModel.totalPages {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
        
    }
    
}


struct MovieCardView: View {
    let movie: Movie

    var body: some View {
        
          NavigationLink(destination: MovieDetailView(movieId: movie.id )) {
                    HStack {
                        CachedAsyncImage(url: movie.fullPosterURL()) { phase in
                            switch phase {
                            case .success(let image):
                                image.resizable().aspectRatio(contentMode: .fill)
                            case .failure(_):
                                Color.red.opacity(0.2).overlay(Image(systemName: "photo"))
                            case .empty:
                                Color.gray.opacity(0.3).overlay(ProgressView())
                            @unknown default:
                                Color.gray.opacity(0.1).overlay(Image(systemName: "questionmark")).accessibilityLabel("Unknown image state")
                            }
                        }
                        .frame(width: 85)
                        .cornerRadius(8)
                        .clipped()
                        VStack(alignment: .leading, spacing: 4) {
                            Text(movie.title)
                                .font(.headline)
                                .fontWeight(.bold)
                            
                            Text(movie.overview)
                                .font(.subheadline)
                                .lineLimit(3)
                                .truncationMode(.tail)
                                .foregroundColor(.secondary)
                            
                            if !movie.releaseDate.isEmpty {
                                Text("Release: \(movie.releaseDate)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Text("Rating: \(unsafe String(format: "%.1f", movie.voteAverage))/10")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.all , 5)
                    
        }
          .padding()
         
        
    }
}

struct MoviesListView_Previews: PreviewProvider {
    static var previews: some View {
        MoviesListView(viewModel: MoviesViewModel(.upcoming))
    }
}
