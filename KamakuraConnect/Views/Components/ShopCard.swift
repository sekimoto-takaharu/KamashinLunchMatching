import SwiftUI

struct ShopCard: View {
    let shop: Shop

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(shop.name)
                        .font(.headline)
                    Text(shop.locationName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "fork.knife")
                    .foregroundStyle(AppTheme.primary)
            }

            HStack {
                Label("\(shop.rating, specifier: "%.1f")", systemImage: "star.fill")
                Spacer()
                Label("社内 \(shop.internalRating, specifier: "%.1f")", systemImage: "heart.fill")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            if let review = shop.reviews.first {
                Text("「\(review.comment)」")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.textPrimary)
                Text("\(review.department)レビュー")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.black.opacity(0.04), lineWidth: 1)
        }
    }
}
