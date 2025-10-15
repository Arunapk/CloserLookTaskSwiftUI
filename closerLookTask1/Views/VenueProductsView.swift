import SwiftUI
import Combine

// MARK: - Venue Products Main View
struct VenueProductsView: View {
    @EnvironmentObject var cartManager: CartManager
    @StateObject private var apiService = APIService.shared
    @State private var products: [Product] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var cancellables = Set<AnyCancellable>()
    
    var body: some View {
        ZStack {
            // Background
            Color.gray.opacity(0.1)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Header Banner
                    headerBanner
                    
                    // Categories Section
                    categoriesSection
                    
                    Spacer(minLength: 100) // Space for cart button
                }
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
        .navigationTitle("Congress 2025")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            loadProducts()
        }
    }
    
    // MARK: - Header Banner
    private var headerBanner: some View {
        ZStack {
            // Background Image Placeholder
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [.blue.opacity(0.3), .red.opacity(0.3)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 200)
            
            // Congress 2025 Logo
            VStack {
                Text("CONGRESS")
                    .font(.system(size: 32, weight: .bold, design: .serif))
                    .foregroundColor(.blue)
                
                Text("2025")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.red)
            }
        }
    }
    
    // MARK: - Categories Section
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Categories")
                .font(.title2)
                .fontWeight(.semibold)
                .padding(.horizontal, 20)
            
            VStack(spacing: 12) {
                categoryRow(
                    title: "Ticketed Events",
                    icon: "ticket.fill",
                    color: .blue,
                    destination: AnyView(TicketedEventsView())
                )
                
                categoryRow(
                    title: "Parking + RV Reservations",
                    icon: "car.fill",
                    color: .yellow,
                    destination: AnyView(ParkingReservationsView())
                )
                
                categoryRow(
                    title: "Merchandise",
                    icon: "tshirt.fill",
                    color: .green,
                    destination: AnyView(MerchandiseView())
                )
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - Category Row
    private func categoryRow(title: String, icon: String, color: Color, destination: AnyView) -> some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color)
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .foregroundColor(.white)
                        .font(.title2)
                }
                
                // Title
                Text(title)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Spacer()
                
                // Chevron
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
                    .font(.caption)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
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
                        .frame(width: 20, height: 20)
                        .background(Color.white.opacity(0.3))
                        .clipShape(Circle())
                }
            }
        }
        .overlay(
            // Badge for cart count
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
        .onTapGesture {
            // Cart navigation will be handled by TabView
        }
    }
    
    // MARK: - Load Products
    private func loadProducts() {
        isLoading = true
        
        apiService.fetchProducts()
            .sink(
                receiveCompletion: { completion in
                    isLoading = false
                    switch completion {
                    case .failure(let error):
                        errorMessage = error.localizedDescription
                        // Fallback to mock data
                        products = apiService.getMockProducts()
                    case .finished:
                        break
                    }
                },
                receiveValue: { fetchedProducts in
                    products = fetchedProducts
                    isLoading = false
                }
            )
            .store(in: &cancellables)
    }
}

// MARK: - Preview
struct VenueProductsView_Previews: PreviewProvider {
    static var previews: some View {
        VenueProductsView()
    }
}
