class Store {
  final int id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double geoFenceRadius;
  final String category;
  final String phone;
  final Map<String, String> hours;
  final List<dynamic> promotions;
  bool isCurrentlyInside;

  Store({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.geoFenceRadius,
    required this.category,
    required this.phone,
    required this.hours,
    required this.promotions,
    this.isCurrentlyInside = false,
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown Store',
      address: json['address'] ?? '',
      latitude: json['latitude']?.toDouble() ?? 0.0,
      longitude: json['longitude']?.toDouble() ?? 0.0,
      geoFenceRadius: (json['radius'] ?? 100).toDouble(),
      category: json['category'] ?? 'General',
      phone: json['phone'] ?? '',
      hours: Map<String, String>.from(json['hours'] ?? {}),
      promotions: List<dynamic>.from(json['promotions'] ?? []),
      isCurrentlyInside: false,
    );
  }

  // Safe method to get the first promotion title
  String get firstPromotion {
    if (promotions.isNotEmpty) {
      final promo = promotions.first;
      // Handle different possible promotion structures
      if (promo is Map<String, dynamic>) {
        return promo['title']?.toString() ??
            promo['description']?.toString() ??
            'Special offer available!';
      } else if (promo is String) {
        return promo;
      }
    }
    return 'Special offer available!';
  }

  // Get promotion description safely
  String getPromotionDescription(int index) {
    if (index >= 0 && index < promotions.length) {
      final promo = promotions[index];
      if (promo is Map<String, dynamic>) {
        return promo['description']?.toString() ??
            promo['title']?.toString() ??
            'Special promotion';
      } else if (promo is String) {
        return promo;
      }
    }
    return 'Special promotion';
  }

  // Get promotion title safely
  String getPromotionTitle(int index) {
    if (index >= 0 && index < promotions.length) {
      final promo = promotions[index];
      if (promo is Map<String, dynamic>) {
        return promo['title']?.toString() ?? 'Special Offer';
      } else if (promo is String) {
        return promo;
      }
    }
    return 'Special Offer';
  }
}