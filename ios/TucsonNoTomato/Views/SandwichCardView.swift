import SwiftUI

struct SandwichCardView: View {
    let sandwich: Sandwich
    @EnvironmentObject var apiClient: APIClient
    @State private var liked: Bool
    @State private var likeCount: Int

    init(sandwich: Sandwich) {
        self.sandwich = sandwich
        _liked = State(initialValue: sandwich.likedByMe)
        _likeCount = State(initialValue: sandwich.likeCount)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: "person.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                Text(sandwich.username)
                    .font(.headline)
                Spacer()
                Text(sandwich.createdAt, style: .relative)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // Photos
            if !sandwich.photos.isEmpty {
                TabView {
                    ForEach(sandwich.photos) { photo in
                        AsyncImage(url: URL(string: photo.url)) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            Rectangle()
                                .fill(.quaternary)
                                .overlay { ProgressView() }
                        }
                    }
                }
                .frame(height: 250)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .tabViewStyle(.page)
            }

            // Title & description
            Text(sandwich.title)
                .font(.title3.bold())

            if let description = sandwich.description {
                Text(description)
                    .font(.body)
                    .foregroundStyle(.secondary)
            }

            // Ingredients
            FlowLayout(spacing: 6) {
                ForEach(sandwich.ingredients, id: \.self) { ingredient in
                    Text(ingredient)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.thinMaterial)
                        .clipShape(Capsule())
                }
            }

            // Location
            if let location = sandwich.locationName {
                Label(location, systemImage: "mappin")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // Like button
            HStack {
                Button {
                    toggleLike()
                } label: {
                    Label("\(likeCount)", systemImage: liked ? "heart.fill" : "heart")
                        .foregroundStyle(liked ? .red : .secondary)
                }
                .buttonStyle(.plain)

                Spacer()
            }
        }
        .padding()
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
    }

    private func toggleLike() {
        let wasLiked = liked
        liked.toggle()
        likeCount += liked ? 1 : -1
        Task {
            do {
                if liked {
                    try await apiClient.likeSandwich(id: sandwich.id)
                } else {
                    try await apiClient.unlikeSandwich(id: sandwich.id)
                }
            } catch {
                liked = wasLiked
                likeCount += wasLiked ? 1 : -1
            }
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                proposal: .unspecified
            )
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            totalHeight = y + rowHeight
        }

        return (CGSize(width: maxWidth, height: totalHeight), positions)
    }
}
