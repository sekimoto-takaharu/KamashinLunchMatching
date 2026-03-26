import MapKit
import SwiftUI

struct MapView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: Shop.kyobashiOfficeCoordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        )
    )

    var body: some View {
        VStack(spacing: 0) {
            Map(position: $cameraPosition) {
                Annotation("京橋オフィス", coordinate: Shop.kyobashiOfficeCoordinate) {
                    VStack(spacing: 4) {
                        Image(systemName: "building.2.crop.circle.fill")
                            .font(.title)
                            .foregroundStyle(AppTheme.primary)
                        Text("Office")
                            .font(.caption2.bold())
                    }
                }

                ForEach(viewModel.shops) { shop in
                    Annotation(shop.name, coordinate: shop.coordinate) {
                        Button {
                            viewModel.selectedShop = shop
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: "fork.knife.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(.white, AppTheme.primary)
                                Text(shop.name)
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(.ultraThinMaterial)
                                    .clipShape(Capsule())
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .frame(height: 320)

            if let selectedShop = viewModel.selectedShop {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        SectionHeader(
                            title: selectedShop.name,
                            subtitle: "中央区京橋2-14-1周辺の本音レビュー"
                        )

                        RatingRow(title: "Google想定評価", value: selectedShop.rating)
                        RatingRow(title: "社内評価", value: selectedShop.internalRating)

                        ForEach(selectedShop.reviews) { review in
                            ReviewCard(review: review)
                        }
                    }
                    .padding(20)
                }
                .background(AppTheme.background)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("マップ & レビュー")
    }
}
