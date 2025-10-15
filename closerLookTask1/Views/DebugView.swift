import SwiftUI

// MARK: - Debug View
struct DebugView: View {
    @EnvironmentObject var cartManager: CartManager
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Debug View")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("This is a simple debug view to test if the app is working")
                .font(.body)
                .multilineTextAlignment(.center)
                .padding()
            
            Text("Cart Items: \(cartManager.itemCount)")
                .font(.headline)
                .foregroundColor(.red)
            
            Button("Add Test Item") {
                let testProduct = Product(
                    id: "test",
                    name: "Test Product",
                    price: 10.00,
                    description: "Test Description",
                    date: "Today",
                    icon: "star",
                    category: "Test"
                )
                cartManager.addToCart(testProduct)
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            Spacer()
        }
        .padding()
    }
}

// MARK: - Preview
struct DebugView_Previews: PreviewProvider {
    static var previews: some View {
        DebugView()
            .environmentObject(CartManager())
    }
}
