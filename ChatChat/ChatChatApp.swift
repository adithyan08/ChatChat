//
//  ChatChatApp.swift
//  ChatChat
//
//  Created by adithyan na on 12/8/25.
//

import SwiftUI
import FirebaseCore
import GoogleSignIn

@main
struct ChatChatApp: App {
    @StateObject private var authManager = AuthenticationManager()
    
    init() {
        FirebaseApp.configure()
        
        // Configure Google Sign-In
        if let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
           let plist = NSDictionary(contentsOfFile: path),
           let clientId = plist["CLIENT_ID"] as? String {
            GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientId)
        }
    }
    
    var body: some Scene {
        WindowGroup {
            Group {
                if authManager.isAuthenticated {
                    ChatRoomListView()
                } else {
                    LoginView()
                }
            }
            .environmentObject(authManager)
        }
    }
}
