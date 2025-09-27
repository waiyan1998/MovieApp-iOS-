
import Foundation

final class  Routes {
     static let accessToken = "eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiJiMWY5MTRkNDI2YTBhN2U0ZTRhY2IwOGQxMmVjN2ZhYSIsIm5iZiI6MTU3MDg5NDc2NC41MTYsInN1YiI6IjVkYTFmM2FjYjg0Zjk0MDAxMzk5NDVlNiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.RSTMXpN2AqwtG3XkTQQAJcYrIFpcHbHn7zTLw_q0h-0"
    
     static let api = "https://api.themoviedb.org/3"
     
    
    final class Movie {
         static let now_playing = api + "/movie/now_playing"
         static let upcoming = api + "/movie/upcoming"
         static let popular = api + "/movie/popular"
         static let detail = api + "/movie/"
         
    }
}


