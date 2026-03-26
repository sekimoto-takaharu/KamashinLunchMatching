import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var isPostingToSlack = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                header
                DailyQuestCard(quest: viewModel.dailyQuest)
                lunchMapSection
                organizerSection
            }
            .padding(20)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Kamakura Connect")
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("社内交流をやわらかく")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("今日のつながり")
                    .font(.largeTitle.bold())
                    .foregroundStyle(AppTheme.textPrimary)
            }

            Spacer()

            Image(systemName: viewModel.currentUser.photoName)
                .font(.system(size: 34))
                .foregroundStyle(AppTheme.primary)
                .frame(width: 56, height: 56)
                .background(AppTheme.primary.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private var lunchMapSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "京橋ランチマップ", subtitle: "社内レビュー付きの近隣候補")

            ForEach(viewModel.shops) { shop in
                ShopCard(shop: shop)
            }
        }
    }

    private var organizerSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "幹事サポート", subtitle: "Slack投票と徳ポイント")

            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(AppTheme.cardBackground)
                .overlay {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("飲み会調整をすばやく開始")
                            .font(.title3.bold())

                        Text("候補店を1つ選んで、Slackに投票投稿。イベント完了後は感謝を徳ポイントとして幹事へ反映できます。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        NavigationLink {
                            OrganizerSupportView()
                        } label: {
                            Label("幹事支援を開く", systemImage: "sparkles.rectangle.stack")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                    .padding(20)
                }
                .frame(minHeight: 180)
        }
    }
}
