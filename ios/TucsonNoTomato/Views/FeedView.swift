import SwiftUI

struct FeedView: View {
    @EnvironmentObject var apiClient: APIClient
    @State private var sandwiches: [Sandwich] = []
    @State private var nextCursor: String?
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            List {
                ForEach(sandwiches) { sandwich in
                    SandwichCardView(sandwich: sandwich)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        .onAppear {
                            if sandwich.id == sandwiches.last?.id {
                                loadMore()
                            }
                        }
                }

                if isLoading {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                    .listRowSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Feed")
            .refreshable { await refresh() }
            .task { await refresh() }
        }
    }

    private func refresh() async {
        isLoading = true
        do {
            let response = try await apiClient.getFeed()
            sandwiches = response.items
            nextCursor = response.nextCursor
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func loadMore() {
        guard let cursor = nextCursor, let beforeId = Int(cursor), !isLoading else { return }
        isLoading = true
        Task {
            do {
                let response = try await apiClient.getFeed(beforeId: beforeId)
                sandwiches.append(contentsOf: response.items)
                nextCursor = response.nextCursor
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
