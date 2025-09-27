//
//  MovieDetailView.swift
//  MovieApp(iOS)
//
//  Created by Wai Yan Pyae Sone  on 10/07/2025.
//


import SwiftUI


struct MovieDetailView: View {
    let movieId: Int
    
    @StateObject private var viewModel = MovieDetailViewModel()

    var body: some View {
       
            ScrollView {
                VStack {
                    if viewModel.isLoading {
                        ProgressView("Loading details...")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    } else if viewModel.errorMessage != nil {
                        Text("Error: \(viewModel.errorMessage!)")
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                        Button("Retry") {
                            viewModel.fetchMovieDetail(id: movieId)
                        }
                    } else if let movie = viewModel.movieDetail {
                        // Backdrop Image
                        CachedAsyncImage(url: movie.fullBackdropURL()) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            case .failure(_):
                                Color.red.opacity(0.2).overlay(Image(systemName: "photo"))
                            case .empty:
                                Color.gray.opacity(0.2).overlay(ProgressView())
                            @unknown default:
                                Color.yellow.opacity(0.2).overlay(Image(systemName: "exclamationmark.triangle"))
                            }
                        }
                        .frame(height: 200)
                        .clipped()
                        .cornerRadius(8)
                        .padding(.horizontal)// Add some rounded corners to the backdrop
                        
                        VStack(alignment: .leading, spacing: 8) {
                            
                            if let tagline = movie.tagline, !tagline.isEmpty {
                                Text("“\(tagline)”")
                                    .font(.title3)
                                    .italic()
                                    .foregroundColor(.secondary)
                            }
                            
                            HStack {
                                Text("Release Date: \(movie.releaseDate)")
                                    .font(.subheadline)
                                Spacer()
                                if let runtime = movie.runtime {
                                    Text("Runtime: \(runtime) min")
                                        .font(.subheadline)
                                }
                            }
                            
                            Text("Rating: \(unsafe String(format: "%.1f", movie.voteAverage))/10 (\(movie.voteCount) votes)")
                                .font(.subheadline)
                            
                            if !movie.genres.isEmpty {
                                Text("Genres: \(movie.genres.map { $0.name }.joined(separator: ", "))")
                                    .font(.subheadline)
                            }
                            
                            if let overview = movie.overview, !overview.isEmpty {
                                Text("Overview")
                                    .font(.headline)
                                    .padding(.top, 8)
                                Text(overview)
                                    .font(.body)
                            }
                            
                            if !movie.productionCompanies.isEmpty {
                                Text("Production Companies")
                                    .font(.headline)
                                    .padding(.top, 8)
                                ForEach(movie.productionCompanies) { company in
                                    Text("- \(company.name) (\(company.originCountry))")
                                        .font(.body)
                                }
                            }
                            
                            if movie.budget > 0 {
                                Text("Budget: \(movie.budget, format: .currency(code: "USD"))")
                                    .font(.caption)
                                    .padding(.top, 4)
                            }
                            if movie.revenue > 0 {
                                Text("Revenue: \(movie.revenue, format: .currency(code: "USD"))")
                                    .font(.caption)
                            }
                        }
                        .padding(.horizontal)
                    } else {
                        Text("Movie details not available.")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    }
                }
                // Add some padding at the bottom
            }
            
            .navigationBarTitleDisplayMode(.automatic)
            .navigationTitle(viewModel.movieDetail?.title ?? "Details")
            .scrollIndicators(.never)
            .onAppear {
                viewModel.fetchMovieDetail(id: movieId)
            }
        
    }
}

struct MovieDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            MovieDetailView(movieId: 846422)
        }
    }
}

