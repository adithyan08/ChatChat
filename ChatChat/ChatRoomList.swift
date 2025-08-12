//
//  ChatRoomListView.swift
//  ChatChat
//
//  Created by adithyan na on 12/8/25.
//

import SwiftUI
import FirebaseAuth

struct ChatRoomListView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var availableRooms = [
        ChatRoom(id: "general", name: "General", description: "General discussion", icon: "message.circle"),
        ChatRoom(id: "tech", name: "Tech Talk", description: "Technology discussions", icon: "laptopcomputer"),
        ChatRoom(id: "random", name: "Random", description: "Random conversations", icon: "shuffle"),
        ChatRoom(id: "gaming", name: "Gaming", description: "Gaming discussions", icon: "gamecontroller"),
        ChatRoom(id: "sports", name: "Sports", description: "Sports discussions", icon: "sportscourt"),
        ChatRoom(id: "music", name: "Music", description: "Music and entertainment", icon: "music.note")
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // User Profile Header
                userProfileHeader
                
                Divider()
                
                // Chat Rooms List
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(availableRooms) { room in
                            NavigationLink(destination: ChatRoomView(room: room)) {
                                ChatRoomCard(room: room)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top)
                }
                .background(Color(.systemGroupedBackground))
            }
            .navigationTitle("Chat Rooms")
            .navigationBarHidden(true) // Hide default navigation bar since we have custom header
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    private var userProfileHeader: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                // User Avatar
                AsyncImage(url: URL(string: authManager.currentUser?.photoURL?.absoluteString ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: "person.circle.fill")
                        .foregroundColor(.gray)
                }
                .frame(width: 60, height: 60)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.blue, lineWidth: 3))
                
                // User Info
                VStack(alignment: .leading, spacing: 6) {
                    Text("Welcome back!")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(authManager.currentUser?.displayName ?? "User")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                        Text("Online")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                // Sign Out Button
                Button(action: {
                    // Immediate sign out without loading state
                    authManager.signOutImmediately()
                }) {
                    VStack(spacing: 6) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.title2)
                        Text("Sign Out")
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(.red)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
                }
            }
            .padding(.horizontal)
            .padding(.top, 10)
            
            // Chat Rooms Title
            HStack {
                Text("Available Chat Rooms")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
                Text("\(availableRooms.count) rooms")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
        .background(Color(.systemBackground))
    }
}

// Chat Room Model
struct ChatRoom: Identifiable {
    let id: String
    let name: String
    let description: String
    let icon: String
}

// Enhanced Chat Room Card View
struct ChatRoomCard: View {
    let room: ChatRoom
    
    var body: some View {
        HStack(spacing: 16) {
            // Room Icon
            Image(systemName: room.icon)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 50, height: 50)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.7)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Circle())
            
            // Room Info
            VStack(alignment: .leading, spacing: 6) {
                Text(room.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(room.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Active indicator and arrow
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 6, height: 6)
                    Text("Active")
                        .font(.caption2)
                        .foregroundColor(.green)
                }
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct ChatRoomListView_Previews: PreviewProvider {
    static var previews: some View {
        ChatRoomListView()
            .environmentObject(AuthenticationManager())
    }
}


import SwiftUI
import FirebaseDatabase
import FirebaseAuth

struct ChatRoomView: View {
    let room: ChatRoom // Your ChatRoom model
    
    @StateObject private var chatViewModel: ChatRoomViewModel
    @State private var newMessage: String = ""
    
    init(room: ChatRoom) {
        self.room = room
        self._chatViewModel = StateObject(wrappedValue: ChatRoomViewModel(roomId: room.id))
    }
    
    var body: some View {
        VStack {
            // Messages List
            ScrollViewReader { scrollProxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(chatViewModel.messages) { message in
                            ChatMessageView(message: message)
                                .id(message.id)
                        }
                    }
                    .padding()
                }
                .onChange(of: chatViewModel.messages.count) { _ in
                    if let lastMessage = chatViewModel.messages.last {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            scrollProxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
            }
            
            Divider()
            
            // Input Area
            HStack {
                TextField("Type a message...", text: $newMessage)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button("Send") {
                    sendMessage()
                }
                .disabled(newMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding()
        }
        .navigationTitle(room.name)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func sendMessage() {
        let trimmed = newMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        chatViewModel.sendMessage(text: trimmed)
        newMessage = ""
    }
}

// You will also need ChatRoomViewModel, ChatMessageView, Message, and ChatRoom model defined similarly.
