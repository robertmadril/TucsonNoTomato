import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var apiClient: APIClient

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button("Log Out", role: .destructive) {
                        apiClient.logout()
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }
}
