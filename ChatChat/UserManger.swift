//
//  UserManger.swift
//  ChatChat
//
//  Created by adithyan na on 12/8/25.
//


import Foundation

class UserManager: ObservableObject {
    static let shared = UserManager()
    
    @Published var currentUserId: String = ""
    @Published var currentUserName: String = ""
    @Published var isUserSelected: Bool = false
    
    private init() {}
    
    func selectUser(id: String, name: String) {
        currentUserId = id
        currentUserName = name
        isUserSelected = true
    }
}

