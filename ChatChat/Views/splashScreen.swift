//
//  splashScreen.swift
//  ChatChat
//
//  Created by adithyan na on 13/8/25.
//

import Foundation
import SwiftUI

struct SplashScreenView: View {
    @State private var circleScale: CGFloat = 1
    @State private var circleOpacity: Double = 1
    @State private var showWhiteOverlay = false
    
    var onAnimationComplete: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
           // CustomCircleView()
                //.frame(width: 100, height: 256)
            Text("ChatChat")
                .font(.largeTitle)
                .bold()
                .foregroundColor(.blue)
            
            
            CustomCircleViewNew(scale: circleScale, opacity: circleOpacity)
                           .frame(width: 50, height: 50)
           
                       
            
            if showWhiteOverlay {
                Color.white
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
        }
        .onAppear {
            // Zoom and fade circle over ~1.2 seconds
            withAnimation(.easeIn(duration: 3)) {
                circleScale = 6.0    // zoom fully
                circleOpacity = 0    // fade out
            }
            
            // After zoom + fade, show white overlay and then signal completion
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation(.easeIn(duration: 2)) {
                    showWhiteOverlay = true
                   
                }
            }
            
            // Signal completion after white overlay showed
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
               
                onAnimationComplete()
            }
        }
    }
}
