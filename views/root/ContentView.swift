import SwiftUI

struct ContentView: View {
 
   
    @Environment(NotificationManager.self) private var notificationManager
    @State private var auth=AuthService.shared
    var body: some View {
        if (auth.user != nil) {
            HomeView()
        }
        else
        {
            AuthGateView()
        }
    
    }
}

#Preview {
    ContentView().environment(NotificationManager())
}
