import Foundation

struct User: Identifiable, Hashable {
    enum AgeGroup: String, CaseIterable, Identifiable {
        case secret = "秘密"
        case twenties = "20代"
        case thirties = "30代"
        case forties = "40代"
        case fiftiesAndAbove = "50代以上"

        var id: String { rawValue }
    }

    let id: UUID
    var name: String
    var department: String
    var role: String
    var joinDate: Date
    var gender: String
    var ageGroup: AgeGroup
    var interests: [String]
    var photoName: String
    var virtuePoint: Int

    init(
        id: UUID = UUID(),
        name: String,
        department: String,
        role: String,
        joinDate: Date,
        gender: String,
        ageGroup: AgeGroup,
        interests: [String],
        photoName: String,
        virtuePoint: Int
    ) {
        self.id = id
        self.name = name
        self.department = department
        self.role = role
        self.joinDate = joinDate
        self.gender = gender
        self.ageGroup = ageGroup
        self.interests = interests
        self.photoName = photoName
        self.virtuePoint = virtuePoint
    }
}
