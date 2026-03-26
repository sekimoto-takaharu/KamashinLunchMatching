import SwiftUI

struct RatingRow: View {
    let title: String
    let value: Double

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Label("\(value, specifier: "%.1f")", systemImage: "star.fill")
                .foregroundStyle(AppTheme.primary)
        }
        .font(.headline)
    }
}
