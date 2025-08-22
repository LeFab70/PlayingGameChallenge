//
//  HomeView.swift
//  PlayingGameSwiftDataAPI
//
//  Created by Fabrice Kouonang on 2025-08-21.
//

import SwiftUI
import FirebaseAuth
import SwiftData
struct HomeView: View {
    @State private var selectedTab = 0
    @State private var auth=AuthService.shared
    @Environment(NotificationManager.self) private var notificationManager
//    let currentUser:FirebaseAuth.User?
    @State private var db = DataBaseService.shared
    var receivedChallenges: [Challenge] {
        db.challenges.filter {
            !$0.isOpen
        }
    }
    @Query(sort:[SortDescriptor(\Score.score,order:.reverse),SortDescriptor(\Score.date)]) private var scores: [Score]
    var body: some View {
        
        NavigationView {
            TabView(selection: $selectedTab) {
                Tab("Games", systemImage: "gamecontroller", value: 0) {
                    GameView()
                }
                
                Tab("Scores", systemImage: "list.bullet", value: 1) {
                    ScoreView()
                }
                .badge(scores.count)
                Tab("Défis", systemImage: "trophy.fill", value: 2) {
                    DefiView()
                }
                .badge(receivedChallenges.count)
                
            }.navigationTitle(Text("Playing Game"))
            .toolbar{
                  toolBarItemLogOut
                }
        }
    }
    var toolBarItemLogOut : some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing){
            Button(action: {
                Task{
                    try? await auth.logout()
                }
            }){
                Image(systemName:"power.circle.fill")
                    .foregroundStyle(.blue.opacity(0.8))
                    .font(.system(size: 40))
            }
        }
    }
    
//    var welcomeUser : some View {
//            Text(currentUser?.email != nil
//                 ? "Welcome \(currentUser?.email ?? "")"
//                 : "unknown user")
//    }
}

#Preview {
    HomeView().environment(NotificationManager())
}
