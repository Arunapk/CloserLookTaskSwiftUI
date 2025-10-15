import SwiftUI

@main
struct CloserLookTask1App: App {
    @StateObject private var cartManager = CartManager()
    @StateObject private var navigationCoordinator = NavigationCoordinator.shared
    @StateObject private var viewProcessor = ViewProcessor.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(cartManager)
        }
    }
}

// MARK: - Main Content View
struct ContentView: View {
    @EnvironmentObject var cartManager: CartManager
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Home Tab - Venue Products
            NavigationView {
                VenueProductsView()
                    .environmentObject(cartManager)
            }
            .tabItem {
                Image(systemName: "house.fill")
                Text("Home")
            }
            .tag(0)
            
            // Location Tab - Map Tracking
            NavigationView {
                LocationTrackingView()
            }
            .tabItem {
                Image(systemName: "location.fill")
                Text("Location")
            }
            .tag(1)
            
            // Cart Tab - Cart Summary
            NavigationView {
                CartView()
                    .environmentObject(cartManager)
            }
            .tabItem {
                Image(systemName: "cart.fill")
                Text("Cart")
            }
            .tag(2)
            .badge(cartManager.itemCount > 0 ? cartManager.itemCount : nil)
        }
        .accentColor(.red)
        .onAppear {
            setupAppearance()
        }
    }
    
    // MARK: - Setup App Appearance
    private func setupAppearance() {
        // Configure tab bar appearance
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBackground
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        
        // Configure navigation bar appearance
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = UIColor.systemRed
        navAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().tintColor = UIColor.white
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(CartManager())
    }
}
