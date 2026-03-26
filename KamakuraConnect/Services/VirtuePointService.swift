import Foundation

struct VirtuePointService {
    func grantPoints(organizerID: User.ID, participantIDs: [User.ID], in users: [User]) -> [User] {
        let bonus = max(participantIDs.count, 1) * 5

        return users.map { user in
            guard user.id == organizerID else { return user }

            var updated = user
            updated.virtuePoint += bonus
            return updated
        }
    }
}
