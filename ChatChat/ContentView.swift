//
//  ContentView.swift
//  ChatChat
//
//  Created by adithyan na on 12/8/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var authManager = AuthenticationManager()
    
    var body: some View {
        Group {
            if authManager.isLoading {
                // Show loading screen while checking auth state
                LoadingView()
            } else if authManager.isAuthenticated {
                // Navigate to ChatRoomListView when authenticated
                ChatRoomListView()
                    .environmentObject(authManager)
            } else {
                // Show login when not authenticated
                LoginView()
                    .environmentObject(authManager)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authManager.isAuthenticated)
    }
}

struct LoadingView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "message.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.blue)
            
            Text("ChatChat")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                .scaleEffect(1.2)
            
            Text("Loading...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

#if DEBUG
// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    
    class MockAuthManager: AuthenticationManager {
        override init() {
            super.init()
            // Set sample state for preview
            self.isLoading = false
            self.isAuthenticated = false // Change to true to preview ChatRoomListView
        }
    }
    
    static var previews: some View {
        Group {
            // Preview in loading state
            ContentView()
                .environmentObject(MockAuthManager())
                .previewDisplayName("Loading State")
            
            // Preview in authenticated state
            ContentView()
                .environmentObject({
                    let mock = MockAuthManager()
                    mock.isAuthenticated = true
                    return mock
                }())
                .previewDisplayName("Authenticated State")
            
            // Preview in login state
            ContentView()
                .environmentObject({
                    let mock = MockAuthManager()
                    mock.isAuthenticated = false
                    return mock
                }())
                .previewDisplayName("Login State")
        }
    }
}
#endif
