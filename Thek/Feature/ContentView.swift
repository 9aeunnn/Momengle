//
//  ContentView.swift
//  Thek
//
//  Created by 이은지 on 5/19/26.
//

import SwiftUI

import SwiftUI
import RealityKit
import ARKit



// MARK: - ARView Wrapper
struct ARViewRepresentable: UIViewRepresentable {
    @ObservedObject var manager: ARManager
    
    func makeUIView(context: Context) -> ARView { 
        manager.arView 
    }
    func updateUIView(_ uiView: ARView, context: Context) {}
}

// MARK: - Main View
struct ContentView: View {
    @StateObject private var manager = ARManager()
    @State private var isStarted = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            ARViewRepresentable(manager: manager)
                .edgesIgnoringSafeArea(.all)
            
            
            TopButton()
            
            if !isStarted {
                StartView(isStarted: $isStarted)
            }
        }
    }
}

#Preview {
    ContentView()
}
