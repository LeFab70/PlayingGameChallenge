//
//  LigthDarkView.swift
//  PlayingGameSwiftDataAPI
//
//  Created by Fabrice Kouonang on 2025-08-11.
//

import SwiftUI

struct LigthDarkView: View {
    @Binding var isDarkMode: Bool
    var body: some View {
        //Toggle("Dark Mode", isOn: $isDarkMode)
        Button(action:{
            isDarkMode.toggle()
        }) {
            Image(systemName: isDarkMode ? "moon.fill" : "sun.max.fill").font(.system(size: 40))
                .foregroundStyle(isDarkMode ? .blue : .yellow)
                .background(Circle().fill(isDarkMode ? .blue.opacity(0.2) : .yellow.opacity(0.2)))
        }
    }
}

#Preview {
    Group {
        LigthDarkView(isDarkMode:.constant(true))
        LigthDarkView(isDarkMode:.constant(false))
    }
}
