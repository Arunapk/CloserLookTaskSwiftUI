import Foundation

// MARK: - Product Models
struct Product: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let price: Double
    let description: String
    let date: String
    let icon: String
    let category: String
    
    var formattedPrice: String {
        return String(format: "$ %.2f", price)
    }
}

struct ProductResponse: Codable {
    let products: [Product]
}

// MARK: - Cart Models
struct CartItem: Identifiable, Hashable {
    let id = UUID()
    let product: Product
    var quantity: Int
    
    var totalPrice: Double {
        return product.price * Double(quantity)
    }
    
    var formattedTotalPrice: String {
        return String(format: "$ %.2f", totalPrice)
    }
}

// MARK: - Cart Summary
struct CartSummary {
    let totalItems: Int
    let totalPrice: Double
    
    var formattedTotalPrice: String {
        return String(format: "$ %.2f", totalPrice)
    }
}
