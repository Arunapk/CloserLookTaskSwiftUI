# Congress 2025 - SwiftUI App

A comprehensive iOS application built with SwiftUI that implements cart functionality for venue products and live location tracking with MapKit.

## Features

### 🛒 Cart Functionality
- **Add to Cart**: Increment product quantity with "+" button
- **Remove from Cart**: Decrement product quantity with "-" button  
- **Real-time Cart Summary**: Displays total items and monetary value
- **Persistent Cart State**: Cart data maintained across app sessions

### 📍 Location Tracking
- **Live Location Display**: Shows user's current location on map
- **Continuous Tracking**: Tracks location as user moves
- **Polyline Path**: Draws path showing user's movement
- **Zoom/Pan Support**: Polyline remains visible during map interactions

### 🎯 Venue Products
- **Multiple Categories**: Ticketed Events, Parking + RV Reservations, Merchandise
- **Product Management**: View, select, and manage venue products
- **API Integration**: Fetches product data from external API
- **Mock Data Fallback**: Uses mock data when API is unavailable

## Architecture

### 📁 Project Structure
```
CloserLookTask1/
├── Models/
│   └── Product.swift              # Data models for products and cart
├── Services/
│   ├── APIService.swift           # API integration and data fetching
│   ├── CartManager.swift          # Cart state management
│   └── LocationManager.swift      # Location tracking and MapKit integration
├── Views/
│   ├── VenueProductsView.swift    # Main venue products screen
│   ├── ParkingReservationsView.swift # Parking products screen
│   ├── TicketedEventsView.swift   # Events products screen
│   ├── MerchandiseView.swift      # Merchandise products screen
│   └── LocationTrackingView.swift # Map and location tracking screen
├── CloserLookTask1App.swift       # Main app entry point
└── Info.plist                     # App configuration and permissions
```

### 🏗️ Architecture Patterns

#### MVVM (Model-View-ViewModel)
- **Models**: `Product`, `CartItem`, `CartSummary`
- **Views**: SwiftUI views for UI presentation
- **ViewModels**: `@StateObject` and `@ObservableObject` for state management

#### Service Layer
- **APIService**: Handles HTTP requests and data parsing
- **CartManager**: Manages cart state and business logic
- **LocationManager**: Handles location services and MapKit integration

#### State Management
- **@StateObject**: For creating and managing observable objects
- **@EnvironmentObject**: For sharing data across view hierarchy
- **@Published**: For reactive state updates
- **Combine**: For reactive programming and data flow

## API Integration

### 🌐 API Endpoint
```
URL: https://mocki.io/v1/b123d891-078b-42b7-91f6-f0abaf9ca9b1
Method: GET
Response: JSON array of products
```

### 📊 Data Flow
1. **API Call**: `APIService.fetchProducts()` makes HTTP request
2. **Data Parsing**: JSON response decoded into `Product` models
3. **State Update**: Products published to views via `@Published`
4. **Error Handling**: Fallback to mock data on API failure
5. **Reactive Updates**: Views automatically update when data changes

### 🔄 API Calling Process
```swift
// 1. Create API service
let apiService = APIService.shared

// 2. Fetch products
apiService.fetchProducts()
    .sink(
        receiveCompletion: { completion in
            // Handle completion/error
        },
        receiveValue: { products in
            // Update UI with products
        }
    )
    .store(in: &cancellables)
```

## Navigation Process

### 🧭 Navigation Flow
```
ContentView (TabView)
├── VenueProductsView (Tab 1)
│   ├── TicketedEventsView
│   ├── ParkingReservationsView
│   └── MerchandiseView
└── LocationTrackingView (Tab 2)
```

### 🔗 Navigation Implementation
- **NavigationView**: Root navigation container
- **NavigationLink**: Programmatic navigation between views
- **TabView**: Tab-based navigation between main sections
- **Custom Navigation**: Custom headers with back buttons and breadcrumbs

### 📱 View Hierarchy
```swift
NavigationView {
    ZStack {
        // Background
        Color.gray.opacity(0.1)
        
        VStack {
            // Custom Navigation Header
            navigationHeader
            
            // Content
            contentView
            
            // Cart Summary (Floating)
            cartSummaryButton
        }
    }
    .navigationBarHidden(true)
}
```

## Cart Functionality Implementation

### 🛒 Cart Manager Features
- **Add Product**: `addToCart(_ product: Product)`
- **Remove Product**: `removeFromCart(_ product: Product)`
- **Get Quantity**: `getQuantity(for product: Product) -> Int`
- **Real-time Summary**: Automatic calculation of totals
- **Persistent State**: Cart maintained across app sessions

### 📊 Cart Operations
```swift
class CartManager: ObservableObject {
    @Published var cartItems: [CartItem] = []
    @Published var cartSummary: CartSummary = CartSummary(totalItems: 0, totalPrice: 0.0)
    
    func addToCart(_ product: Product) {
        if let index = cartItems.firstIndex(where: { $0.product.id == product.id }) {
            cartItems[index].quantity += 1
        } else {
            let newItem = CartItem(product: product, quantity: 1)
            cartItems.append(newItem)
        }
    }
    
    func removeFromCart(_ product: Product) {
        guard let index = cartItems.firstIndex(where: { $0.product.id == product.id }) else { return }
        
        if cartItems[index].quantity > 1 {
            cartItems[index].quantity -= 1
        } else {
            cartItems.remove(at: index)
        }
    }
}
```

## Location Tracking Implementation

### 📍 Location Manager Features
- **Permission Handling**: Requests location permissions
- **Continuous Tracking**: Updates location as user moves
- **Polyline Drawing**: Creates path from location coordinates
- **Map Integration**: Integrates with MapKit for visualization

### 🗺️ MapKit Integration
```swift
class LocationManager: NSObject, ObservableObject {
    @Published var location: CLLocation?
    @Published var pathCoordinates: [CLLocationCoordinate2D] = []
    @Published var isTracking = false
    
    private let locationManager = CLLocationManager()
    
    func startTracking() {
        locationManager.startUpdatingLocation()
        isTracking = true
    }
    
    func stopTracking() {
        locationManager.stopUpdatingLocation()
        isTracking = false
    }
}
```

### 🎯 Map View Implementation
```swift
struct MapViewRepresentable: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    let pathCoordinates: [CLLocationCoordinate2D]
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.showsUserLocation = true
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        updatePolyline(mapView: mapView)
        mapView.setRegion(region, animated: true)
    }
}
```

## Setup Instructions

### 🔧 Requirements
- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

### 📱 Installation
1. Clone the repository
2. Open `CloserLookTask1.xcodeproj` in Xcode
3. Build and run on iOS Simulator or device

### 🔐 Permissions
The app requires location permissions. Add to `Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs location access to track your movement and display your current location on the map.</string>
```

### 🌐 API Configuration
Update the API endpoint in `APIService.swift`:
```swift
private let baseURL = "https://mocki.io/v1/b123d891-078b-42b7-91f6-f0abaf9ca9b1"
```

## Key Features Demonstrated

### ✅ Cart Functionality Requirements
1. **Add to Cart**: ✅ + button increments quantity
2. **Remove from Cart**: ✅ - button decrements quantity  
3. **Cart Summary Display**: ✅ Real-time totals at bottom of screen

### ✅ Location Tracking Requirements
1. **Current Location Display**: ✅ Shows user location on map
2. **Continuous Tracking**: ✅ Updates location as user moves
3. **Polyline Path**: ✅ Draws path showing user movement
4. **Zoom/Pan Support**: ✅ Polyline remains visible during interactions

### ✅ API Integration
1. **HTTP Requests**: ✅ Fetch products from external API
2. **Error Handling**: ✅ Fallback to mock data on failure
3. **Reactive Updates**: ✅ UI updates automatically with data changes

## Technical Highlights

- **SwiftUI**: Modern declarative UI framework
- **Combine**: Reactive programming for data flow
- **MapKit**: Native iOS mapping and location services
- **CoreLocation**: Location services and permissions
- **MVVM Architecture**: Clean separation of concerns
- **Service Layer**: Modular and testable code structure
- **Error Handling**: Robust error handling with fallbacks
- **State Management**: Reactive state with @Published properties

## Future Enhancements

- [ ] User authentication and profiles
- [ ] Payment integration
- [ ] Push notifications
- [ ] Offline data caching
- [ ] Advanced cart features (save for later, favorites)
- [ ] Enhanced location features (geofencing, location history)
- [ ] Dark mode support
- [ ] Accessibility improvements
