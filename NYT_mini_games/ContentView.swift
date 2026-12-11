import SwiftUI

struct MainMenuView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Choose a Game")
                    .font(.largeTitle)
                    .padding()
                
                Grid {
                    GridRow {
                        gameButton("Wordle", color: .blue)
                        gameButton("Strands", color: .green)
                    }
                    GridRow {
                        gameButton("Mini", color: .yellow)
                        gameButton("Connections", color: .orange)
                    }
                }
                .padding()
            }
        }
        .environment(\.colorScheme, .light)  // Forces light mode in the app
    }
    
    @ViewBuilder
    private func gameButton(_ title: String, color: Color) -> some View {
        NavigationLink(destination: getDestinationView(for: title)) {
            Text(title)
                .font(.title3)  // Slightly smaller font for better fit
                .padding()
                .frame(width: 150, height: 100)  // Fixed size to ensure uniformity
                .background(color)
                .foregroundColor(.white)
                .cornerRadius(10)
                .multilineTextAlignment(.center)  // Center text both horizontally and vertically
                .lineLimit(2)  // Allow two lines for better fitting
                .minimumScaleFactor(0.7)  // Scale down the font if necessary
                .padding(.horizontal, 5)  // Add some extra padding for text to fit more easily
        }
    }
    
    private func getDestinationView(for game: String) -> some View {
        switch game {
        case "Wordle":
            return AnyView(WordleView())
        case "Connections":
            return AnyView(ConnectionsView())  // Navigates to ConnectionsView
        case "Strands":
            return AnyView(StrandsView())
        case "Mini":
            return AnyView(ContentView())
        default:
            return AnyView(PlaceholderView(gameName: game))
        }
    }
}

struct PlaceholderView: View {
    let gameName: String
    
    var body: some View {
        Text("\(gameName) is not implemented yet.")
            .font(.title)
            .padding()
    }
}

struct MainMenuView_Previews: PreviewProvider {
    static var previews: some View {
        MainMenuView()
    }
}
