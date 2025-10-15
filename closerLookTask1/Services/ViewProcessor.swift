import SwiftUI
import Combine

// MARK: - View Processor
class ViewProcessor: ObservableObject {
    @Published var currentView: AppView = .home
    @Published var navigationStack: [AppView] = [.home]
    
    static let shared = ViewProcessor()
    
    private init() {}
    
    // MARK: - Navigation Methods
    func navigateTo(_ view: AppView) {
        currentView = view
        
        // Add to navigation stack if not already present
        if !navigationStack.contains(view) {
            navigationStack.append(view)
        }
    }
    
    func navigateBack() {
        guard navigationStack.count > 1 else { return }
        
        navigationStack.removeLast()
        currentView = navigationStack.last ?? .home
    }
    
    func navigateToRoot() {
        navigationStack = [.home]
        currentView = .home
    }
    
    // MARK: - Specific Navigation Methods
    func showHome() {
        navigateTo(.home)
    }
    
    func showLocation() {
        navigateTo(.location)
    }
    
    func showCart() {
        navigateTo(.cart)
    }
    
    func showParkingReservations() {
        navigateTo(.parkingReservations)
    }
    
    func showTicketedEvents() {
        navigateTo(.ticketedEvents)
    }
    
    func showMerchandise() {
        navigateTo(.merchandise)
    }
    
    func showCheckout() {
        navigateTo(.checkout)
    }
    
    // MARK: - Navigation State
    var canGoBack: Bool {
        navigationStack.count > 1
    }
    
    var currentTitle: String {
        switch currentView {
        case .home:
            return "Congress 2025"
        case .location:
            return "Location Tracking"
        case .cart:
            return "Shopping Cart"
        case .parkingReservations:
            return "Parking + RV Reservations"
        case .ticketedEvents:
            return "Ticketed Events"
        case .merchandise:
            return "Merchandise"
        case .checkout:
            return "Checkout"
        }
    }
}

// MARK: - App View Enum
enum AppView: CaseIterable, Identifiable {
    case home
    case location
    case cart
    case parkingReservations
    case ticketedEvents
    case merchandise
    case checkout
    
    var id: String {
        switch self {
        case .home:
            return "home"
        case .location:
            return "location"
        case .cart:
            return "cart"
        case .parkingReservations:
            return "parkingReservations"
        case .ticketedEvents:
            return "ticketedEvents"
        case .merchandise:
            return "merchandise"
        case .checkout:
            return "checkout"
        }
    }
    
    var tabItem: TabItem? {
        switch self {
        case .home:
            return TabItem(icon: "house.fill", title: "Home", tag: 0)
        case .location:
            return TabItem(icon: "location.fill", title: "Location", tag: 1)
        case .cart:
            return TabItem(icon: "cart.fill", title: "Cart", tag: 2)
        default:
            return nil
        }
    }
}

// MARK: - Tab Item
struct TabItem {
    let icon: String
    let title: String
    let tag: Int
}

// MARK: - View Extensions
extension View {
    func withViewProcessor() -> some View {
        self.environmentObject(ViewProcessor.shared)
    }
}
