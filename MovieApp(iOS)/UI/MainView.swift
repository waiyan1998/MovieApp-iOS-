import SwiftUI
import Foundation

struct MainView: View {
    @State private var selectedCategory = MovieCategory.nowPlaying
    

    var body: some View {
        NavigationView {
            TabView(selection: $selectedCategory) {
                ForEach(MovieCategory.allCases, id: \.self) { category in
                    
                    MoviesListView(viewModel: MoviesViewModel(category))
                       
                    
                }
            }
            .navigationViewStyle(.automatic)
            .tabViewStyle(.sidebarAdaptable)
            .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarTitle(selectedCategory.rawValue)
            
        }
        
        
        
        
    }
           
            
          
        
       
    }


#Preview {
    
    MainView()
    
}
