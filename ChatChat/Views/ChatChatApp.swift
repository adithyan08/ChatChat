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
    @StateObject private var faceIDManager = FaceIDManager()

    // Persistent lock state
    @State private var isLocked = UserDefaults.standard.bool(forKey: "isAppLocked")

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
                    if isLocked && !faceIDManager.isUnlocked {
                        AnyView(
                            LockScreenView(faceIDManager: faceIDManager) {
                                faceIDManager.authenticate()
                            }
                            .transition(.opacity)
                        )
                    } else {
                        AnyView(
                            ChatRoomListView()
                                .environmentObject(authManager)
                                .transition(.move(edge: .trailing))
                        )
                    }
                } else {
                    AnyView(
                        LoginView()
                            .environmentObject(authManager)
                    )
                }
            }

            .onReceive(faceIDManager.$isUnlocked) { unlocked in
                if unlocked && isLocked {
                    isLocked = false
                    UserDefaults.standard.set(false, forKey: "isAppLocked")
                }
            }
        }
    }
}
