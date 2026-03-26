import SwiftUI

struct ReviewCard: View {
    let review: ShopReview

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(review.department, systemImage: "building.2")
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.primary)
            Text(review.comment)
                .font(.body)
                .foregroundStyle(AppTheme.textPrimary)
        }
        .padding(16)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
