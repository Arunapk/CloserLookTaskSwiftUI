import Foundation
import Combine

// MARK: - Cart Manager
class CartManager: ObservableObject {
    @Published var cartItems: [CartItem] = []
    @Published var cartSummary: CartSummary = CartSummary(totalItems: 0, totalPrice: 0.0)
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupCartSummaryObserver()
    }
    
    // MARK: - Cart Operations
    
    /// Add product to cart or increment quantity
    func addToCart(_ product: Product) {
        if let index = cartItems.firstIndex(where: { $0.product.id == product.id }) {
            // Product exists, increment quantity
            cartItems[index].quantity += 1
        } else {
            // New product, add to cart
            let newItem = CartItem(product: product, quantity: 1)
            cartItems.append(newItem)
        }
    }
    
    /// Remove product from cart or decrement quantity
    func removeFromCart(_ product: Product) {
        guard let index = cartItems.firstIndex(where: { $0.product.id == product.id }) else { return }
        
        if cartItems[index].quantity > 1 {
            // Decrement quantity
            cartItems[index].quantity -= 1
        } else {
            // Remove from cart
            cartItems.remove(at: index)
        }
    }
    
    /// Get quantity of specific product in cart
    func getQuantity(for product: Product) -> Int {
        return cartItems.first(where: { $0.product.id == product.id })?.quantity ?? 0
    }
    
    /// Check if product is in cart
    func isInCart(_ product: Product) -> Bool {
        return cartItems.contains(where: { $0.product.id == product.id })
    }
    
    /// Clear entire cart
    func clearCart() {
        cartItems.removeAll()
    }
    
    // MARK: - Private Methods
    
    private func setupCartSummaryObserver() {
        $cartItems
            .map { items in
                let totalItems = items.reduce(0) { $0 + $1.quantity }
                let totalPrice = items.reduce(0.0) { $0 + $1.totalPrice }
                return CartSummary(totalItems: totalItems, totalPrice: totalPrice)
            }
            .assign(to: \.cartSummary, on: self)
            .store(in: &cancellables)
    }
}

// MARK: - Cart Summary Extensions
extension CartManager {
    var isEmpty: Bool {
        return cartItems.isEmpty
    }
    
    var itemCount: Int {
        return cartSummary.totalItems
    }
    
    var totalPrice: Double {
        return cartSummary.totalPrice
    }
    
    var formattedTotalPrice: String {
        return cartSummary.formattedTotalPrice
    }
}
