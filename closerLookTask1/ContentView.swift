//
//  ContentView.swift
//  closerLookTask1
//
//  Created by HTS-676 on 13/10/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var cartManager: CartManager
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Home Tab - Venue Products
            NavigationView {
                VenueProductsView()
                    .environmentObject(cartManager)
            }
            .tabItem {
                Image(systemName: "house.fill")
                Text("Home")
            }
            .tag(0)
            
            // Location Tab - Map Tracking
            NavigationView {
                LocationTrackingView()
            }
            .tabItem {
                Image(systemName: "location.fill")
                Text("Location")
            }
            .tag(1)
            
            // Cart Tab - Cart Summary
            NavigationView {
                CartView()
                    .environmentObject(cartManager)
            }
            .tabItem {
                Image(systemName: "cart.fill")
                Text("Cart")
            }
            .tag(2)
            .badge(cartManager.itemCount > 0 ? cartManager.itemCount : 0)
        }
        .accentColor(.red)
        .onAppear {
            setupAppearance()
        }
    }
    
    // MARK: - Setup App Appearance
    private func setupAppearance() {
        // Configure tab bar appearance
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBackground
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        
        // Configure navigation bar appearance
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = UIColor.systemRed
        navAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().tintColor = UIColor.white
    }
}

#Preview {
    ContentView()
        .environmentObject(CartManager())
}
