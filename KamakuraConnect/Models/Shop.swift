import Foundation
import MapKit

struct ShopReview: Identifiable, Hashable {
    let id: UUID
    let department: String
    let comment: String

    init(id: UUID = UUID(), department: String, comment: String) {
        self.id = id
        self.department = department
        self.comment = comment
    }
}

struct Shop: Identifiable, Hashable {
    let id: UUID
    var name: String
    var rating: Double
    var internalRating: Double
    var reviews: [ShopReview]
    var locationName: String
    var coordinate: CLLocationCoordinate2D

    init(
        id: UUID = UUID(),
        name: String,
        rating: Double,
        internalRating: Double,
        reviews: [ShopReview],
        locationName: String,
        coordinate: CLLocationCoordinate2D
    ) {
        self.id = id
        self.name = name
        self.rating = rating
        self.internalRating = internalRating
        self.reviews = reviews
        self.locationName = locationName
        self.coordinate = coordinate
    }
}

extension Shop {
    static func == (lhs: Shop, rhs: Shop) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

extension Shop {
    static let kyobashiOfficeCoordinate = CLLocationCoordinate2D(
        latitude: 35.67655,
        longitude: 139.77083
    )
}
