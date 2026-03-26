import Foundation
import MapKit

@MainActor
final class AppViewModel: ObservableObject {
    @Published var currentUser: User
    @Published var members: [User]
    @Published var shops: [Shop]
    @Published var selectedShop: Shop?
    @Published var slackStatusMessage: String?

    private let slackService: SlackWebhookService
    private let virtueService: VirtuePointService

    init(
        currentUser: User = MockData.users[0],
        members: [User] = MockData.users,
        shops: [Shop] = MockData.shops,
        slackService: SlackWebhookService = SlackWebhookService(),
        virtueService: VirtuePointService = VirtuePointService()
    ) {
        self.currentUser = currentUser
        self.members = members
        self.shops = shops
        self.selectedShop = shops.first
        self.slackService = slackService
        self.virtueService = virtueService
    }

    var dailyQuest: DailyQuest {
        MockData.dailyQuest
    }

    func updateProfile(_ updatedUser: User) {
        currentUser = updatedUser

        if let index = members.firstIndex(where: { $0.id == updatedUser.id }) {
            members[index] = updatedUser
        }
    }

    func startSlackVote(for shop: Shop) async {
        do {
            let message = try await slackService.postVote(for: shop, organizer: currentUser)
            slackStatusMessage = message
        } catch {
            slackStatusMessage = error.localizedDescription
        }
    }

    func grantVirtuePoints(to organizerID: User.ID, from participantIDs: [User.ID]) {
        members = virtueService.grantPoints(
            organizerID: organizerID,
            participantIDs: participantIDs,
            in: members
        )

        if let updatedCurrent = members.first(where: { $0.id == currentUser.id }) {
            currentUser = updatedCurrent
        }
    }

    var mapRegion: MKCoordinateRegion {
        MKCoordinateRegion(
            center: Shop.kyobashiOfficeCoordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        )
    }
}
