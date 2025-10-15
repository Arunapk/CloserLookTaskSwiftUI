import SwiftUI

// MARK: - Cart View
struct CartView: View {
    @EnvironmentObject var cartManager: CartManager
    @State private var showingCheckout = false
    
    var body: some View {
        ZStack {
            // Background
            Color.gray.opacity(0.1)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Navigation Header
                navigationHeader
                
                if cartManager.isEmpty {
                    emptyCartView
                } else {
                    cartContentView
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingCheckout) {
            CheckoutView()
                .environmentObject(cartManager)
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
                    Spacer()
                    
                    Text("Shopping Cart")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
        }
        .frame(height: 100)
    }
    
    // MARK: - Empty Cart View
    private var emptyCartView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "cart")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text("Your cart is empty")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("Add some products to get started")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            NavigationLink(destination: VenueProductsView()) {
                Text("Browse Products")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 12)
                    .background(Color.red)
                    .cornerRadius(25)
            }
            
            Spacer()
        }
        .padding(.horizontal, 40)
    }
    
    // MARK: - Cart Content View
    private var cartContentView: some View {
        VStack(spacing: 0) {
            // Cart Items List
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(cartManager.cartItems) { item in
                        CartItemView(item: item)
                            .environmentObject(cartManager)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
            
            // Cart Summary
            cartSummaryView
        }
    }
    
    // MARK: - Cart Summary View
    private var cartSummaryView: some View {
        VStack(spacing: 16) {
            Divider()
            
            VStack(spacing: 12) {
                HStack {
                    Text("Total Items:")
                        .font(.body)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(cartManager.cartSummary.totalItems)")
                        .font(.body)
                        .fontWeight(.semibold)
                }
                
                HStack {
                    Text("Total Amount:")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    Text(cartManager.cartSummary.formattedTotalPrice)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                }
                
                Button(action: {
                    showingCheckout = true
                }) {
                    Text("Proceed to Checkout")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.red)
                        .cornerRadius(12)
                }
                
                Button(action: {
                    cartManager.clearCart()
                }) {
                    Text("Clear Cart")
                        .font(.subheadline)
                        .foregroundColor(.red)
                        .padding(.vertical, 8)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(Color.white)
        }
    }
}

// MARK: - Cart Item View
struct CartItemView: View {
    let item: CartItem
    @EnvironmentObject var cartManager: CartManager
    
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
                Text(item.product.name)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("\(item.quantity) × \(item.product.formattedPrice)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(item.formattedTotalPrice)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.red)
            }
            
            Spacer()
            
            // Quantity Controls
            VStack(spacing: 8) {
                Button(action: {
                    cartManager.addToCart(item.product)
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.green)
                }
                
                Text("\(item.quantity)")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .frame(width: 30)
                
                Button(action: {
                    cartManager.removeFromCart(item.product)
                }) {
                    Image(systemName: "minus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.red)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

// MARK: - Checkout View
struct CheckoutView: View {
    @EnvironmentObject var cartManager: CartManager
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Spacer()
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.green)
                
                Text("Checkout Complete!")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Thank you for your purchase")
                    .font(.body)
                    .foregroundColor(.secondary)
                
                VStack(spacing: 8) {
                    Text("Total Amount:")
                        .font(.headline)
                    
                    Text(cartManager.cartSummary.formattedTotalPrice)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                
                Button(action: {
                    cartManager.clearCart()
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Text("Continue Shopping")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.red)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Checkout")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Close") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

// MARK: - Preview
struct CartView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            CartView()
                .environmentObject(CartManager())
            
            CartView()
                .environmentObject({
                    let manager = CartManager()
                    let product = Product(
                        id: "1",
                        name: "PBR Congress parking pass",
                        price: 25.00,
                        description: "Day pass - PBR Congress - Oct 10,2025",
                        date: "Oct 10,2025",
                        icon: "parking",
                        category: "Parking"
                    )
                    manager.addToCart(product)
                    manager.addToCart(product)
                    return manager
                }())
        }
    }
}
