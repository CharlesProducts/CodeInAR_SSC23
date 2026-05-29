//
//  SwiftChallengeApp.swift
//  SwiftChallenge
//
//  Created by Charles de Pluvié on 01/04/2023.
//

import SwiftUI

@main
struct SwiftChallengeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                //.preferredColorScheme(.dark)
        }
    }
}

extension View {
    
    func hAlign(_ alignement: Alignment) -> some View {
        self
            .frame(maxWidth: .infinity, alignment: alignement)
    }
    
    func vAlign(_ alignement : Alignment) -> some View {
        self
            .frame(maxHeight: .infinity, alignment: alignement)
    }

    
}


extension Color {
    
    public static let menuBg : Color = Color(UIColor(red: 57/255, green: 59/255, blue: 67/255, alpha: 1))
    public static let secondMenuBg : Color = Color(UIColor(red: 94/255, green: 96/255, blue: 104/255, alpha: 1))
    public static let codeBg : Color = Color(UIColor(red: 43/255, green: 48/255, blue: 59/255, alpha: 1))
    
}
