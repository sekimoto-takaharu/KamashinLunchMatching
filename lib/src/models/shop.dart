enum ShopArea { kyobashi, nihonbashi, hatchobori }

extension ShopAreaLabel on ShopArea {
  String get label {
    switch (this) {
      case ShopArea.kyobashi:
        return '京橋';
      case ShopArea.nihonbashi:
        return '日本橋';
      case ShopArea.hatchobori:
        return '八丁堀';
    }
  }
}

enum PriceRange { budget, standard, premium }

extension PriceRangeLabel on PriceRange {
  String get label {
    switch (this) {
      case PriceRange.budget:
        return '~999円';
      case PriceRange.standard:
        return '1000-1499円';
      case PriceRange.premium:
        return '1500円~';
    }
  }
}

enum PaymentMethod { cash, card, qr }

extension PaymentMethodLabel on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.cash:
        return '現金';
      case PaymentMethod.card:
        return 'カード';
      case PaymentMethod.qr:
        return 'QR決済';
    }
  }
}

enum CuisineType { washoku, yoshoku, chuka }

extension CuisineTypeLabel on CuisineType {
  String get label {
    switch (this) {
      case CuisineType.washoku:
        return '和食';
      case CuisineType.yoshoku:
        return '洋食';
      case CuisineType.chuka:
        return '中華';
    }
  }
}

class ShopReview {
  const ShopReview({required this.department, required this.comment});

  final String department;
  final String comment;
}

class Shop {
  const Shop({
    required this.id,
    required this.name,
    required this.rating,
    required this.internalRating,
    required this.reviews,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.area,
    required this.priceRange,
    required this.paymentMethods,
    required this.cuisineType,
  });

  final String id;
  final String name;
  final double rating;
  final double internalRating;
  final List<ShopReview> reviews;
  final String location;
  final double latitude;
  final double longitude;
  final ShopArea area;
  final PriceRange priceRange;
  final List<PaymentMethod> paymentMethods;
  final CuisineType cuisineType;

  Shop copyWith({
    String? id,
    String? name,
    double? rating,
    double? internalRating,
    List<ShopReview>? reviews,
    String? location,
    double? latitude,
    double? longitude,
    ShopArea? area,
    PriceRange? priceRange,
    List<PaymentMethod>? paymentMethods,
    CuisineType? cuisineType,
  }) {
    return Shop(
      id: id ?? this.id,
      name: name ?? this.name,
      rating: rating ?? this.rating,
      internalRating: internalRating ?? this.internalRating,
      reviews: reviews ?? this.reviews,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      area: area ?? this.area,
      priceRange: priceRange ?? this.priceRange,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      cuisineType: cuisineType ?? this.cuisineType,
    );
  }
}
