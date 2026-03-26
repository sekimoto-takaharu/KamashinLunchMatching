import SwiftUI

struct DailyQuestCard: View {
    let quest: DailyQuest

    var body: some View {
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        AppTheme.primary.opacity(0.95),
                        AppTheme.primary.opacity(0.72),
                        Color(red: 230 / 255, green: 239 / 255, blue: 223 / 255)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(alignment: .topTrailing) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(.white.opacity(0.15))
                    .padding()
            }
            .overlay {
                VStack(alignment: .leading, spacing: 12) {
                    Text("デイリークエスト")
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.9))
                    Text(quest.title)
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Text(quest.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.9))
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minHeight: 180)
    }
}
