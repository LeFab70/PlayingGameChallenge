//
//  AuthGateView.swift
//  GymApp
//
//  Created by Fabrice Kouonang on 2025-08-16.
//

//Pour savoir si afficher signup ou signin
import SwiftUI

struct AuthGateView: View {
    @State var isLogin: Bool = true
    var body: some View {
       ZStack{
           imageGame
           VStack{
               //header
                welcomeGame
               Spacer(minLength: 16)
              //content
                content
                Spacer(minLength: 16)
              //footer
                footer
               }
           .padding()

        }
    }
    
    var imageGame: some View {
        Image("backgroundImage")
          .resizable()
          .scaledToFill()
          .ignoresSafeArea()
          .opacity(0.15)
    }
    
    var welcomeGame: some View {
        VStack{
            Text("Bienvenue au jeu de calcul")
                .font(.largeTitle)
                .padding(.vertical)
            Image(systemName: "gamecontroller.fill")
                           .resizable()
                           .scaledToFit()
                           .frame(width: 100, height: 100)
                           .foregroundStyle(Color.blue.gradient.opacity(0.7))
                           .padding(.vertical, 20)
            Text(String(localized: "DescribeGame"))
                .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .fixedSize(horizontal: false, vertical: true)
        }.frame(maxHeight: .infinity, alignment: .top)
            
    }
    var content: some View {
        VStack{
                
             if isLogin{
                 LoginView()
                     
             }
             else {
                 RegisterView()
             }
        }.frame(maxWidth: 400)
            .padding(.horizontal, 20)
            .background(.thinMaterial.opacity(0.25), in: RoundedRectangle(cornerRadius: 16))
    }
    var footer: some View {
        VStack{
            Button(" \(isLogin ? "No Account? Signup" : "  Have an account Signin")") {
                withAnimation {
                    isLogin.toggle()
                }
               
            }.font(.subheadline)
            .foregroundColor(.blue)
                   
            }.frame(maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, 20)
    }
}

#Preview {
    AuthGateView()
}
