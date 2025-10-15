import SwiftUI

// MARK: - Test Content View
struct TestContentView: View {
    @EnvironmentObject var cartManager: CartManager
    
    var body: some View {
        TabView {
            // Home Tab
            NavigationView {
                VStack(spacing: 20) {
                    Text("Congress 2025")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                    
                    Text("Welcome to the venue products app!")
                        .font(.title2)
                        .multilineTextAlignment(.center)
                        .padding()
                    
                    NavigationLink(destination: ParkingReservationsView()) {
                        Text("View Parking Reservations")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.red)
                            .cornerRadius(10)
                    }
                    
                    Spacer()
                }
                .navigationTitle("Home")
            }
            .tabItem {
                Image(systemName: "house.fill")
                Text("Home")
            }
            
            // Location Tab
            NavigationView {
                LocationTrackingView()
            }
            .tabItem {
                Image(systemName: "location.fill")
                Text("Location")
            }
            
            // Cart Tab
            NavigationView {
                CartView()
            }
            .tabItem {
                Image(systemName: "cart.fill")
                Text("Cart")
            }
            .badge(cartManager.itemCount > 0 ? cartManager.itemCount : 0)
        }
        .accentColor(.red)
    }
}

// MARK: - Preview
struct TestContentView_Previews: PreviewProvider {
    static var previews: some View {
        TestContentView()
            .environmentObject(CartManager())
    }
}
