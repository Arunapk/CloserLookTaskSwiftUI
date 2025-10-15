import SwiftUI
import Combine

// MARK: - Parking Reservations View
struct ParkingReservationsView: View {
    @EnvironmentObject var cartManager: CartManager
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var apiService = APIService.shared
    @State private var products: [Product] = []
    @State private var isLoading = true
    @State private var cancellables = Set<AnyCancellable>()
    
    var body: some View {
        ZStack {
            // Background
            Color.gray.opacity(0.1)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Navigation Header
                navigationHeader
                
                // Breadcrumbs
                breadcrumbsView
                
                // Products List
                productsList
                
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
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .medium))
                            Text("Back")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text("Parking + RV Reservations")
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
    
    // MARK: - Breadcrumbs
    private var breadcrumbsView: some View {
        HStack {
            Text("ing + RV Reservations > Parking > Congress parking pass")
                .font(.caption)
                .foregroundColor(.gray)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
            
            Spacer()
        }
        .background(Color.gray.opacity(0.2))
    }
    
    // MARK: - Products List
    private var productsList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(products.filter { $0.category == "Parking" }) { product in
                    ProductCardView(product: product)
                        .environmentObject(cartManager)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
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
                    case .failure(_):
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

// MARK: - Product Card View
struct ProductCardView: View {
    let product: Product
    @EnvironmentObject var cartManager: CartManager
    
    private var quantity: Int {
        cartManager.getQuantity(for: product)
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Product Icon
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.yellow)
                    .frame(width: 60, height: 60)
                
                VStack(spacing: 4) {
                    Image(systemName: "p.circle.fill")
                        .foregroundColor(.black)
                        .font(.title2)
                    
                    Image(systemName: "car.fill")
                        .foregroundColor(.black)
                        .font(.caption)
                }
            }
            
            // Product Details
            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(product.formattedPrice)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(product.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Quantity Controls
            quantityControls
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Quantity Controls
    private var quantityControls: some View {
        HStack(spacing: 0) {
            // Decrement Button
            Button(action: {
                cartManager.removeFromCart(product)
            }) {
                Image(systemName: "minus")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.gray)
                    .frame(width: 32, height: 32)
                    .background(Color.gray.opacity(0.1))
            }
            .disabled(quantity == 0)
            
            // Quantity Display
            Text("\(quantity)")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
                .frame(width: 40, height: 32)
                .background(Color.gray.opacity(0.1))
            
            // Increment Button
            Button(action: {
                cartManager.addToCart(product)
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.gray)
                    .frame(width: 32, height: 32)
                    .background(Color.gray.opacity(0.1))
            }
        }
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Preview
struct ParkingReservationsView_Previews: PreviewProvider {
    static var previews: some View {
        ParkingReservationsView()
            .environmentObject(CartManager())
    }
}
