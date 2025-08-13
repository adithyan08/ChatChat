//
//  TabBarMenu.swift
//  ChatChat
//
//  Created by adithyan na on 13/8/25.
//

import Foundation
import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @StateObject private var faceIDManager = FaceIDManager()
    
    @State private var isLocked = UserDefaults.standard.bool(forKey: "isAppLocked")

    var body: some View {
        TabView {
            // 🟢 Tab 1: Chat rooms
            NavigationView {
                ChatRoomListView()
                    .environmentObject(authManager)
                    .transition(.move(edge: .trailing))
                    .navigationBarHidden(true)
                    .toolbar(.hidden, for: .navigationBar)
                    .ignoresSafeArea(.container, edges: .top)

            }
            .tabItem {
                Label("Chat", systemImage: "message.fill")
            }
            
            // 🎮 Tab 2: Games
            GamesView()
                .tabItem {
                    Label("Games", systemImage: "gamecontroller.fill")
                }
            
            // ⚙️ Tab 3: Settings
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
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
