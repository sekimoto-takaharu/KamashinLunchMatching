import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    @State private var name = ""
    @State private var department = ""
    @State private var role = ""
    @State private var joinDate = Date()
    @State private var gender = ""
    @State private var ageGroup: User.AgeGroup = .secret
    @State private var interestsText = ""

    var body: some View {
        Form {
            Section("基本情報") {
                TextField("名前", text: $name)
                TextField("部署", text: $department)
                TextField("職種", text: $role)
                DatePicker("入社年月", selection: $joinDate, displayedComponents: .date)
                TextField("性別", text: $gender)

                Picker("年齢層", selection: $ageGroup) {
                    ForEach(User.AgeGroup.allCases) { group in
                        Text(group.rawValue).tag(group)
                    }
                }
            }

            Section("興味・関心") {
                TextField("タグをカンマ区切りで入力", text: $interestsText)
            }

            Section("貢献") {
                HStack {
                    Text("現在の徳ポイント")
                    Spacer()
                    Text("\(viewModel.currentUser.virtuePoint)")
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.primary)
                }
            }

            Button("プロフィールを保存") {
                saveProfile()
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.primary)
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.background)
        .navigationTitle("プロフィール")
        .onAppear(perform: populateForm)
    }

    private func populateForm() {
        let user = viewModel.currentUser
        name = user.name
        department = user.department
        role = user.role
        joinDate = user.joinDate
        gender = user.gender
        ageGroup = user.ageGroup
        interestsText = user.interests.joined(separator: ", ")
    }

    private func saveProfile() {
        var updated = viewModel.currentUser
        updated.name = name
        updated.department = department
        updated.role = role
        updated.joinDate = joinDate
        updated.gender = gender
        updated.ageGroup = ageGroup
        updated.interests = interestsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        viewModel.updateProfile(updated)
    }
}
