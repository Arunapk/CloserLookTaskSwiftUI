import SwiftUI
import Combine

// MARK: - Navigation Coordinator
class NavigationCoordinator: ObservableObject {
    @Published var selectedTab: Int = 0
    @Published var showingCart = false
    
    static let shared = NavigationCoordinator()
    
    private init() {}
    
    // MARK: - Tab Navigation
    func switchToTab(_ tab: Int) {
        selectedTab = tab
    }
    
    func switchToHome() {
        selectedTab = 0
    }
    
    func switchToLocation() {
        selectedTab = 1
    }
    
    func switchToCart() {
        selectedTab = 2
    }
    
    // MARK: - Cart Navigation
    func showCart() {
        showingCart = true
    }
    
    func hideCart() {
        showingCart = false
    }
}

// MARK: - Navigation Extensions
extension View {
    func withNavigationCoordinator() -> some View {
        self.environmentObject(NavigationCoordinator.shared)
    }
}
