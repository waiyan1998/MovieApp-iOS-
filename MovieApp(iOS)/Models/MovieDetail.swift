//
//  MovieDetail.swift
//  MovieApp(iOS)
//
//  Created by Wai Yan Pyae Sone  on 10/07/2025.
//

import Foundation


struct MovieDetail:  Codable {
    let adult: Bool
    let backdropPath: String?
    let belongsToCollection: MovieCollection? // Could be a Collection object, often null
    let budget: Int
    let genres: [Genre]
    let homepage: String?
    let id: Int
    let imdbID: String?
    let originalLanguage: String
    let originalTitle: String
    let overview: String?
    let popularity: Double
    let posterPath: String?
    let productionCompanies: [ProductionCompany]
    let productionCountries: [ProductionCountry]
    let releaseDate: String
    let revenue: Int
    let runtime: Int?
    let spokenLanguages: [SpokenLanguage]
    let status: String
    let tagline: String?
    let title: String
    let video: Bool
    let voteAverage: Double
    let voteCount: Int

   

    // Helper for full image URL
   
    func fullPosterURL(size: String = "w500")  -> URL? {
        guard let path = posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/\(size)\(path)")
    }
    
    
    func fullBackdropURL(size: String = "w1280")  -> URL? {
        guard let path = backdropPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/\(size)\(path)")
    }
    
    enum CodingKeys: String, CodingKey {
        case adult
        case backdropPath = "backdrop_path"
        case belongsToCollection = "belongs_to_collection"
        case budget
        case genres
        case homepage
        case id
        case imdbID = "imdb_id"
        case originalLanguage = "original_language"
        case originalTitle = "original_title"
        case overview
        case popularity
        case posterPath = "poster_path"
        case productionCompanies = "production_companies"
        case productionCountries = "production_countries"
        case releaseDate = "release_date"
        case revenue
        case runtime
        case spokenLanguages = "spoken_languages"
        case status
        case tagline
        case title
        case video
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
    }
}

// Sub-structs for MovieDetail

struct MovieCollection:  Codable {
    let id: Int
    let name: String
    let posterPath: String?
    let backdropPath: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
    }
}

struct Genre:  Codable {
    let id: Int
    let name: String

    enum CodingKeys: String, CodingKey {
        case id
        case name
    }
}

struct ProductionCompany:  Codable, Identifiable {
    let id: Int
    let logoPath: String?
    let name: String
    let originCountry: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case logoPath = "logo_path"
        case name
        case originCountry = "origin_country"
    }

    
}

struct ProductionCountry:  Codable {
    let iso3166_1: Int?
    let name: String?
    
    enum CodingKeys: String ,CodingKey {
        case iso3166_1
        case name = "name"
    }

    
}

struct SpokenLanguage:  Codable {
    let englishName: String
    let iso639_1: String
    let name: String
    enum CodingKeys: String , CodingKey {
        case englishName = "english_name"
        case iso639_1 = "iso_639_1"
        case name = "name"
    }

   
}

