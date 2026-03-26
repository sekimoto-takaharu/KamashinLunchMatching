import Foundation
import MapKit

enum MockData {
    static let users: [User] = [
        User(
            name: "高橋 美咲",
            department: "営業部",
            role: "法人営業",
            joinDate: Calendar.current.date(from: DateComponents(year: 2022, month: 4)) ?? .now,
            gender: "女性",
            ageGroup: .thirties,
            interests: ["寺社巡り", "カフェ", "散歩"],
            photoName: "person.crop.circle.fill",
            virtuePoint: 128
        ),
        User(
            name: "佐々木 健",
            department: "開発部",
            role: "iOSエンジニア",
            joinDate: Calendar.current.date(from: DateComponents(year: 2023, month: 1)) ?? .now,
            gender: "男性",
            ageGroup: .twenties,
            interests: ["ラーメン", "写真", "旅行"],
            photoName: "person.crop.circle",
            virtuePoint: 64
        ),
        User(
            name: "山口 由香",
            department: "人事部",
            role: "採用",
            joinDate: Calendar.current.date(from: DateComponents(year: 2021, month: 9)) ?? .now,
            gender: "女性",
            ageGroup: .secret,
            interests: ["読書", "和菓子", "ヨガ"],
            photoName: "person.crop.circle.badge.checkmark",
            virtuePoint: 92
        )
    ]

    static let shops: [Shop] = [
        Shop(
            name: "京橋 みどり食堂",
            rating: 4.2,
            internalRating: 4.6,
            reviews: [
                ShopReview(department: "開発部", comment: "回転が早く、ランチ会でも使いやすい。"),
                ShopReview(department: "営業部", comment: "定食の安定感が高く、初対面でも会話が持つ。")
            ],
            locationName: "京橋エリア",
            coordinate: CLLocationCoordinate2D(latitude: 35.67694, longitude: 139.77152)
        ),
        Shop(
            name: "徳彩堂 Kitchen",
            rating: 4.4,
            internalRating: 4.8,
            reviews: [
                ShopReview(department: "人事部", comment: "落ち着いた席で1on1ランチに向いている。"),
                ShopReview(department: "経営企画部", comment: "和モダンな雰囲気で来客前にも安心。")
            ],
            locationName: "京橋エリア",
            coordinate: CLLocationCoordinate2D(latitude: 35.67595, longitude: 139.77011)
        ),
        Shop(
            name: "Kyobashi Bistro 縁",
            rating: 4.1,
            internalRating: 4.3,
            reviews: [
                ShopReview(department: "営業部", comment: "飲み会の一次会にちょうどよい価格帯。"),
                ShopReview(department: "開発部", comment: "大人数予約がしやすく、幹事向け。")
            ],
            locationName: "京橋エリア",
            coordinate: CLLocationCoordinate2D(latitude: 35.67722, longitude: 139.76987)
        )
    ]

    static let dailyQuest = DailyQuest(
        title: "今日は人事部のメンバーとランチに行こう！",
        subtitle: "部署を越えた1回の会話が、次の協力をつくります。"
    )
}
