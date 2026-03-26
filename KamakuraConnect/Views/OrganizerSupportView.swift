import SwiftUI

struct OrganizerSupportView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var selectedShopID: Shop.ID?
    @State private var selectedParticipants = Set<User.ID>()
    @State private var isSubmitting = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SectionHeader(title: "Slack投票", subtitle: "候補店を選んで投稿")

                ForEach(viewModel.shops) { shop in
                    Button {
                        selectedShopID = shop.id
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(shop.name)
                                    .font(.headline)
                                Text("社内評価 \(shop.internalRating, specifier: "%.1f")")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: selectedShopID == shop.id ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(AppTheme.primary)
                        }
                        .padding(16)
                        .background(AppTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    Task {
                        guard let shop = viewModel.shops.first(where: { $0.id == selectedShopID }) else { return }
                        isSubmitting = true
                        await viewModel.startSlackVote(for: shop)
                        isSubmitting = false
                    }
                } label: {
                    Label(isSubmitting ? "投稿中..." : "Slackで投票開始", systemImage: "paperplane.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(selectedShopID == nil || isSubmitting)

                if let status = viewModel.slackStatusMessage {
                    Text(status)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Divider()

                SectionHeader(title: "徳ポイント付与", subtitle: "参加者から幹事へ感謝を反映")

                ForEach(otherMembers) { member in
                    Button {
                        toggle(member.id)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(member.name)
                                    .font(.headline)
                                Text("\(member.department) / \(member.role)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: selectedParticipants.contains(member.id) ? "heart.fill" : "heart")
                                .foregroundStyle(AppTheme.primary)
                        }
                        .padding(16)
                        .background(AppTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                Button("イベント完了として徳ポイントを付与") {
                    viewModel.grantVirtuePoints(
                        to: viewModel.currentUser.id,
                        from: Array(selectedParticipants)
                    )
                    selectedParticipants.removeAll()
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            .padding(20)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("幹事支援")
        .onAppear {
            selectedShopID = selectedShopID ?? viewModel.shops.first?.id
        }
    }

    private var otherMembers: [User] {
        viewModel.members.filter { $0.id != viewModel.currentUser.id }
    }

    private func toggle(_ memberID: User.ID) {
        if selectedParticipants.contains(memberID) {
            selectedParticipants.remove(memberID)
        } else {
            selectedParticipants.insert(memberID)
        }
    }
}
