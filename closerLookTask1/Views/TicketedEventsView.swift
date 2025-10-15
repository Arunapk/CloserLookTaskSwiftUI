import SwiftUI
import Combine

// MARK: - Ticketed Events View
struct TicketedEventsView: View {
    @EnvironmentObject var cartManager: CartManager
    @StateObject private var apiService = APIService.shared
    @State private var products: [Product] = []
    @State private var cancellables = Set<AnyCancellable>()
    
    var body: some View {
        ZStack {
            Color.gray.opacity(0.1)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Navigation Header
                navigationHeader
                
                // Products List
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(products.filter { $0.category == "Ticketed Events" }) { product in
                            ProductCardView(product: product)
                                .environmentObject(cartManager)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
                
                Spacer()
            }
            
            // Cart Summary (Bottom Right)
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    cartSummaryButton
                }
                .padding(.trailing, 20)
                .padding(.bottom, 100)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            loadProducts()
        }
    }
    
    // MARK: - Navigation Header
    private var navigationHeader: some View {
        ZStack {
            Color.red
                .ignoresSafeArea(edges: .top)
            
            VStack(spacing: 0) {
                // Status Bar
                HStack {
                    Text("8:02")
                        .foregroundColor(.white)
                        .font(.system(size: 14, weight: .medium))
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "wifi")
                            .foregroundColor(.white)
                            .font(.caption)
                        
                        Image(systemName: "battery.100")
                            .foregroundColor(.white)
                            .font(.caption)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 5)
                
                // Navigation Bar
                HStack {
                    NavigationLink(destination: VenueProductsView()) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .medium))
                            Text("Back")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text("Ticketed Events")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    // Invisible spacer to center title
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .medium))
                        Text("Back")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .opacity(0)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
        }
        .frame(height: 100)
    }
    
    // MARK: - Cart Summary Button
    private var cartSummaryButton: some View {
        ZStack {
            Circle()
                .fill(Color.red)
                .frame(width: 60, height: 60)
                .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
            
            VStack(spacing: 2) {
                Image(systemName: "cart.fill")
                    .foregroundColor(.white)
                    .font(.title2)
                
                if cartManager.itemCount > 0 {
                    Text("\(cartManager.itemCount)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
            }
        }
        .overlay(
            Group {
                if cartManager.itemCount > 0 {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 20, height: 20)
                        .overlay(
                            Text("\(cartManager.itemCount)")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        )
                        .offset(x: 20, y: -20)
                }
            }
        )
    }
    
    // MARK: - Load Products
    private func loadProducts() {
        apiService.fetchProducts()
            .sink(
                receiveCompletion: { completion in
                    switch completion {
                    case .failure(_):
                        products = apiService.getMockProducts()
                    case .finished:
                        break
                    }
                },
                receiveValue: { fetchedProducts in
                    products = fetchedProducts
                }
            )
            .store(in: &cancellables)
    }
}

// MARK: - Preview
struct TicketedEventsView_Previews: PreviewProvider {
    static var previews: some View {
        TicketedEventsView()
            .environmentObject(CartManager())
    }
}
