import SwiftUI

@main
struct TucsonNoTomatoApp: App {
    @StateObject private var apiClient = APIClient.shared

    var body: some Scene {
        WindowGroup {
            if apiClient.isAuthenticated {
                MainTabView()
                    .environmentObject(apiClient)
            } else {
                LoginView()
                    .environmentObject(apiClient)
            }
        }
    }
}
