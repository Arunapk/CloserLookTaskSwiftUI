import Foundation
import Combine

// MARK: - API Service
class APIService: ObservableObject {
    static let shared = APIService()
    
    private let baseURL = "https://mocki.io/v1/b123d891-078b-42b7-91f6-f0abaf9ca9b1"
    private let session = URLSession.shared
    
    private init() {}
    
    // MARK: - Fetch Products
    func fetchProducts() -> AnyPublisher<[Product], Error> {
        guard let url = URL(string: baseURL) else {
            return Fail(error: APIError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: ProductResponse.self, decoder: JSONDecoder())
            .map(\.products)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Mock Data (for development/testing)
    func getMockProducts() -> [Product] {
        return [
            Product(
                id: "1",
                name: "PBR Congress parking pass",
                price: 25.00,
                description: "Day pass - PBR Congress - Oct 10,2025",
                date: "Oct 10,2025",
                icon: "parking",
                category: "Parking"
            ),
            Product(
                id: "2",
                name: "Freestyle reining parking pass",
                price: 25.00,
                description: "Day Pass - Freestyle reining - October 03,2025",
                date: "October 03,2025",
                icon: "parking",
                category: "Parking"
            ),
            Product(
                id: "3",
                name: "Congress VIP Ticket",
                price: 150.00,
                description: "VIP seating with premium amenities",
                date: "Oct 10,2025",
                icon: "ticket",
                category: "Ticketed Events"
            )
        ]
    }
}

// MARK: - API Errors
enum APIError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case networkError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received"
        case .decodingError:
            return "Failed to decode data"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
