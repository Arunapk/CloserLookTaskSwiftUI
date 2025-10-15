//
//  closerLookTask1App.swift
//  closerLookTask1
//
//  Created by HTS-676 on 13/10/25.
//

import SwiftUI

@main
struct closerLookTask1App: App {
    @StateObject private var cartManager = CartManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(cartManager)
        }
    }
}
