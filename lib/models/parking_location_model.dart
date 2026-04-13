// lib/models/parking_location_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ParkingLocationModel {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final int totalSlots;
  final int availableSlots;
  final double pricePerHour; // KES
  final List<String> amenities;
  final String? imageUrl;
  final double rating;
  final int reviewCount;
  final bool isOpen24Hours;
  final String openTime;
  final String closeTime;
  final bool hasCCTV;
  final bool hasEVCharging;
  final bool hasCoveredParking;
  final bool isDynamicPricing;
  final double? peakPriceMultiplier;

  ParkingLocationModel({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.totalSlots,
    required this.availableSlots,
    required this.pricePerHour,
    this.amenities = const [],
    this.imageUrl,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isOpen24Hours = false,
    this.openTime = '06:00',
    this.closeTime = '22:00',
    this.hasCCTV = false,
    this.hasEVCharging = false,
    this.hasCoveredParking = false,
    this.isDynamicPricing = false,
    this.peakPriceMultiplier,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  double get occupancyRate =>
      totalSlots > 0 ? (totalSlots - availableSlots) / totalSlots : 0;

  bool get isAvailable => availableSlots > 0;

  /// Returns current price considering demand-based pricing
  double get currentPrice {
    if (!isDynamicPricing || peakPriceMultiplier == null) return pricePerHour;
    final hour = DateTime.now().hour;
    final isPeakHour = (hour >= 7 && hour <= 9) || (hour >= 17 && hour <= 19);
    final isHighOccupancy = occupancyRate > 0.8;
    if (isPeakHour || isHighOccupancy) {
      return pricePerHour * (peakPriceMultiplier ?? 1.5);
    }
    return pricePerHour;
  }

  String get availabilityLabel {
    if (!isAvailable) return 'Full';
    if (availableSlots <= 5) return 'Almost Full';
    return 'Available';
  }

  factory ParkingLocationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ParkingLocationModel(
      id: doc.id,
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      totalSlots: data['total_slots'] ?? 0,
      availableSlots: data['available_slots'] ?? 0,
      pricePerHour: (data['price_per_hour'] as num?)?.toDouble() ?? 0,
      amenities: List<String>.from(data['amenities'] ?? []),
      imageUrl: data['image_url'],
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: data['review_count'] ?? 0,
      isOpen24Hours: data['is_open_24_hours'] ?? false,
      openTime: data['open_time'] ?? '06:00',
      closeTime: data['close_time'] ?? '22:00',
      hasCCTV: data['has_cctv'] ?? false,
      hasEVCharging: data['has_ev_charging'] ?? false,
      hasCoveredParking: data['has_covered_parking'] ?? false,
      isDynamicPricing: data['is_dynamic_pricing'] ?? false,
      peakPriceMultiplier: (data['peak_price_multiplier'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'total_slots': totalSlots,
        'available_slots': availableSlots,
        'price_per_hour': pricePerHour,
        'amenities': amenities,
        'image_url': imageUrl,
        'rating': rating,
        'review_count': reviewCount,
        'is_open_24_hours': isOpen24Hours,
        'open_time': openTime,
        'close_time': closeTime,
        'has_cctv': hasCCTV,
        'has_ev_charging': hasEVCharging,
        'has_covered_parking': hasCoveredParking,
        'is_dynamic_pricing': isDynamicPricing,
        'peak_price_multiplier': peakPriceMultiplier,
      };

  ParkingLocationModel copyWith({int? availableSlots}) {
    return ParkingLocationModel(
      id: id,
      name: name,
      address: address,
      latitude: latitude,
      longitude: longitude,
      totalSlots: totalSlots,
      availableSlots: availableSlots ?? this.availableSlots,
      pricePerHour: pricePerHour,
      amenities: amenities,
      imageUrl: imageUrl,
      rating: rating,
      reviewCount: reviewCount,
      isOpen24Hours: isOpen24Hours,
      openTime: openTime,
      closeTime: closeTime,
      hasCCTV: hasCCTV,
      hasEVCharging: hasEVCharging,
      hasCoveredParking: hasCoveredParking,
      isDynamicPricing: isDynamicPricing,
      peakPriceMultiplier: peakPriceMultiplier,
    );
  }
}

/// Mock data for Nairobi parking locations
List<Map<String, dynamic>> nairobiParkingData = [
  {
    'name': 'CBD Upper Hill Parking',
    'address': 'Upper Hill, Nairobi',
    'latitude': -1.2955,
    'longitude': 36.8177,
    'total_slots': 120,
    'available_slots': 45,
    'price_per_hour': 150.0,
    'amenities': ['CCTV', 'Security Guard', 'Covered'],
    'has_cctv': true,
    'has_covered_parking': true,
    'is_open_24_hours': true,
    'rating': 4.5,
    'review_count': 234,
    'is_dynamic_pricing': true,
    'peak_price_multiplier': 1.5,
  },
  {
    'name': 'Westgate Mall Parking',
    'address': 'Westlands, Nairobi',
    'latitude': -1.2676,
    'longitude': 36.8060,
    'total_slots': 400,
    'available_slots': 180,
    'price_per_hour': 100.0,
    'amenities': ['CCTV', 'EV Charging', 'Covered', 'Disabled Friendly'],
    'has_cctv': true,
    'has_ev_charging': true,
    'has_covered_parking': true,
    'is_open_24_hours': false,
    'open_time': '08:00',
    'close_time': '22:00',
    'rating': 4.7,
    'review_count': 567,
  },
  {
    'name': 'Yaya Centre Parking',
    'address': 'Kilimani, Nairobi',
    'latitude': -1.2919,
    'longitude': 36.7834,
    'total_slots': 200,
    'available_slots': 12,
    'price_per_hour': 120.0,
    'amenities': ['CCTV', 'Security', 'Covered'],
    'has_cctv': true,
    'has_covered_parking': true,
    'is_open_24_hours': false,
    'open_time': '07:00',
    'close_time': '21:00',
    'rating': 4.2,
    'review_count': 189,
    'is_dynamic_pricing': true,
    'peak_price_multiplier': 1.3,
  },
  {
    'name': 'I&M Bank Tower Parking',
    'address': 'Kenyatta Avenue, Nairobi CBD',
    'latitude': -1.2845,
    'longitude': 36.8193,
    'total_slots': 80,
    'available_slots': 0,
    'price_per_hour': 200.0,
    'amenities': ['CCTV', 'Valet', 'Covered'],
    'has_cctv': true,
    'has_covered_parking': true,
    'is_open_24_hours': false,
    'open_time': '06:00',
    'close_time': '20:00',
    'rating': 4.6,
    'review_count': 134,
  },
  {
    'name': 'Two Rivers Mall Parking',
    'address': 'Limuru Road, Runda',
    'latitude': -1.2142,
    'longitude': 36.8009,
    'total_slots': 1500,
    'available_slots': 890,
    'price_per_hour': 80.0,
    'amenities': ['CCTV', 'EV Charging', 'Covered', 'Free WiFi'],
    'has_cctv': true,
    'has_ev_charging': true,
    'has_covered_parking': true,
    'is_open_24_hours': false,
    'open_time': '09:00',
    'close_time': '22:00',
    'rating': 4.8,
    'review_count': 892,
  },
  {
    'name': 'Garden City Mall Parking',
    'address': 'Thika Superhighway, Nairobi',
    'latitude': -1.2295,
    'longitude': 36.8671,
    'total_slots': 800,
    'available_slots': 320,
    'price_per_hour': 80.0,
    'amenities': ['CCTV', 'Security', 'Outdoor'],
    'has_cctv': true,
    'is_open_24_hours': false,
    'open_time': '09:00',
    'close_time': '21:00',
    'rating': 4.3,
    'review_count': 445,
  },
  {
    'name': 'Nairobi Hospital Parking',
    'address': 'Argwings Kodhek Rd, Nairobi',
    'latitude': -1.2998,
    'longitude': 36.8012,
    'total_slots': 150,
    'available_slots': 67,
    'price_per_hour': 100.0,
    'amenities': ['CCTV', '24/7 Security', 'Covered'],
    'has_cctv': true,
    'has_covered_parking': true,
    'is_open_24_hours': true,
    'rating': 3.9,
    'review_count': 201,
  },
  {
    'name': 'Sarit Centre Parking',
    'address': 'Westlands, Nairobi',
    'latitude': -1.2637,
    'longitude': 36.8072,
    'total_slots': 300,
    'available_slots': 95,
    'price_per_hour': 110.0,
    'amenities': ['CCTV', 'Security', 'Covered'],
    'has_cctv': true,
    'has_covered_parking': true,
    'is_open_24_hours': false,
    'open_time': '08:00',
    'close_time': '22:00',
    'rating': 4.4,
    'review_count': 312,
  },
];
