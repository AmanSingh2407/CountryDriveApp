class VehicleModel {
  final String id;
  final String make;
  final String model;
  final String variant;
  final String category; // HATCHBACK, SEDAN, SUV, SCOOTY, BIKE
  final String vehicleType; // CAR, TWO_WHEELER
  final String fuelType; // PETROL, DIESEL, ELECTRIC, HYBRID, CNG
  final String transmission; // MANUAL, AUTOMATIC
  final int seatingCapacity;
  final String color;
  final int manufacturingYear;
  final String registrationNumber;
  final double hourlyRate;
  final double dailyRate;
  final double securityDeposit;
  final int includedKm;
  final double extraKmRate;
  final double extraHourRate;
  final double rating;
  final int totalReviews;
  final int totalTrips;
  final String primaryImageUrl;
  final List<String> images;
  final String city;
  final String locationAddress;
  final double? latitude;
  final double? longitude;
  final bool isAvailable;
  final String status; // APPROVED, PENDING, REJECTED
  final String hostName;
  final String hostPhone;
  final bool isVerified;
  final String? description;

  const VehicleModel({
    required this.id,
    required this.make,
    required this.model,
    required this.variant,
    required this.category,
    required this.vehicleType,
    required this.fuelType,
    required this.transmission,
    required this.seatingCapacity,
    required this.color,
    required this.manufacturingYear,
    required this.registrationNumber,
    required this.hourlyRate,
    required this.dailyRate,
    required this.securityDeposit,
    required this.includedKm,
    required this.extraKmRate,
    required this.extraHourRate,
    this.rating = 4.8,
    this.totalReviews = 0,
    this.totalTrips = 0,
    required this.primaryImageUrl,
    this.images = const [],
    required this.city,
    required this.locationAddress,
    this.latitude,
    this.longitude,
    this.isAvailable = true,
    this.status = 'APPROVED',
    required this.hostName,
    required this.hostPhone,
    this.isVerified = true,
    this.description,
  });

  String get displayName => '$make $model $variant'.trim();

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    List<String> parseImages() {
      final img = json['images'];
      if (img is List) {
        return img.map((e) => e.toString()).toList();
      }
      return [];
    }

    return VehicleModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      make: json['make']?.toString() ?? 'Vehicle',
      model: json['model']?.toString() ?? '',
      variant: json['variant']?.toString() ?? '',
      category: (json['category']?.toString() ?? 'HATCHBACK').toUpperCase(),
      vehicleType: (json['vehicleType']?.toString() ?? 'CAR').toUpperCase(),
      fuelType: (json['fuelType']?.toString() ?? 'PETROL').toUpperCase(),
      transmission: (json['transmission']?.toString() ?? 'MANUAL').toUpperCase(),
      seatingCapacity: int.tryParse(json['seatingCapacity']?.toString() ?? '5') ?? 5,
      color: json['color']?.toString() ?? 'White',
      manufacturingYear: int.tryParse(json['manufacturingYear']?.toString() ?? '2023') ?? 2023,
      registrationNumber: json['registrationNumber']?.toString() ?? '',
      hourlyRate: double.tryParse(json['hourlyRate']?.toString() ?? '150') ?? 150.0,
      dailyRate: double.tryParse(json['dailyRate']?.toString() ?? '1800') ?? 1800.0,
      securityDeposit: double.tryParse(json['securityDeposit']?.toString() ?? '3000') ?? 3000.0,
      includedKm: int.tryParse(json['includedKm']?.toString() ?? '300') ?? 300,
      extraKmRate: double.tryParse(json['extraKmRate']?.toString() ?? '12') ?? 12.0,
      extraHourRate: double.tryParse(json['extraHourRate']?.toString() ?? '150') ?? 150.0,
      rating: double.tryParse(json['rating']?.toString() ?? '4.8') ?? 4.8,
      totalReviews: int.tryParse(json['totalReviews']?.toString() ?? '12') ?? 12,
      totalTrips: int.tryParse(json['totalTrips']?.toString() ?? '24') ?? 24,
      primaryImageUrl: json['primaryImageUrl']?.toString() ??
          (json['images'] is List && (json['images'] as List).isNotEmpty ? json['images'][0].toString() : ''),
      images: parseImages(),
      city: json['city']?.toString() ?? 'Delhi NCR',
      locationAddress: json['locationAddress']?.toString() ?? json['addressLine']?.toString() ?? 'City Hub, Delhi NCR',
      latitude: double.tryParse(json['latitude']?.toString() ?? '28.6139'),
      longitude: double.tryParse(json['longitude']?.toString() ?? '77.2090'),
      isAvailable: json['isAvailable'] == null ? true : (json['isAvailable'] as bool),
      status: (json['status']?.toString() ?? 'APPROVED').toUpperCase(),
      hostName: json['hostName']?.toString() ?? json['owner']?['name']?.toString() ?? 'CountryDrive Host',
      hostPhone: json['hostPhone']?.toString() ?? json['owner']?['phone']?.toString() ?? '+919876543211',
      isVerified: json['isVerified'] == null ? true : (json['isVerified'] as bool),
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'make': make,
    'model': model,
    'variant': variant,
    'category': category,
    'vehicleType': vehicleType,
    'fuelType': fuelType,
    'transmission': transmission,
    'seatingCapacity': seatingCapacity,
    'color': color,
    'manufacturingYear': manufacturingYear,
    'registrationNumber': registrationNumber,
    'hourlyRate': hourlyRate,
    'dailyRate': dailyRate,
    'securityDeposit': securityDeposit,
    'includedKm': includedKm,
    'extraKmRate': extraKmRate,
    'extraHourRate': extraHourRate,
    'rating': rating,
    'totalReviews': totalReviews,
    'totalTrips': totalTrips,
    'primaryImageUrl': primaryImageUrl,
    'images': images,
    'city': city,
    'locationAddress': locationAddress,
    'latitude': latitude,
    'longitude': longitude,
    'isAvailable': isAvailable,
    'status': status,
    'hostName': hostName,
    'hostPhone': hostPhone,
    'isVerified': isVerified,
    'description': description,
  };
}

class BannerModel {
  final String id;
  final String title;
  final String subtitle;
  final String? imageUrl;
  final String? actionUrl;

  const BannerModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.imageUrl,
    this.actionUrl,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) => BannerModel(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    subtitle: json['subtitle']?.toString() ?? '',
    imageUrl: json['imageUrl']?.toString() ?? json['image']?.toString(),
    actionUrl: json['actionUrl']?.toString(),
  );
}
