import '../domain/vehicle_model.dart';
import '../domain/vehicle_repository.dart';

class MockVehicleRepository implements VehicleRepository {
  final List<VehicleModel> _vehicles = [
    const VehicleModel(
      id: 'v0',
      make: 'TVS',
      model: 'Jupiter',
      variant: '125',
      category: 'SCOOTY',
      vehicleType: 'TWO_WHEELER',
      fuelType: 'PETROL',
      transmission: 'AUTOMATIC',
      seatingCapacity: 2,
      color: 'White',
      manufacturingYear: 2024,
      registrationNumber: 'DL-03-CD-1122',
      hourlyRate: 59.0,
      dailyRate: 590.0,
      securityDeposit: 1000.0,
      includedKm: 150,
      extraKmRate: 4.0,
      extraHourRate: 59.0,
      rating: 4.9,
      totalReviews: 64,
      totalTrips: 120,
      primaryImageUrl: 'assets/images/Modern White Scooter Product Render.png',
      images: ['assets/images/Modern White Scooter Product Render.png'],
      city: 'Delhi NCR',
      locationAddress: 'Karol Bagh Metro Hub, New Delhi',
      latitude: 28.6517,
      longitude: 77.1906,
      isAvailable: true,
      status: 'APPROVED',
      hostName: 'Suresh Kumar',
      hostPhone: '+919876543215',
      isVerified: true,
      description: 'Brand new TVS Jupiter 125 scooter. Extremely comfortable city commuter with front fuel filling and USB charging.',
    ),
    const VehicleModel(
      id: 'v1',
      make: 'Hyundai',
      model: 'Creta',
      variant: 'SX (O) Turbo',
      category: 'SUV',
      vehicleType: 'CAR',
      fuelType: 'PETROL',
      transmission: 'AUTOMATIC',
      seatingCapacity: 5,
      color: 'Polar White',
      manufacturingYear: 2024,
      registrationNumber: 'DL-01-AB-1234',
      hourlyRate: 180.0,
      dailyRate: 2400.0,
      securityDeposit: 3000.0,
      includedKm: 300,
      extraKmRate: 14.0,
      extraHourRate: 180.0,
      rating: 4.9,
      totalReviews: 28,
      totalTrips: 42,
      primaryImageUrl: 'assets/images/White Modern SUV Studio Render.png',
      images: ['assets/images/White Modern SUV Studio Render.png'],
      city: 'Delhi NCR',
      locationAddress: 'Connaught Place Metro Hub, New Delhi',
      latitude: 28.6315,
      longitude: 77.2167,
      isAvailable: true,
      status: 'APPROVED',
      hostName: 'Vikram Sharma',
      hostPhone: '+919876543211',
      isVerified: true,
      description: 'Brand new 2024 Hyundai Creta Turbo with panoramic sunroof, ventilated seats and Bose audio.',
    ),
    const VehicleModel(
      id: 'v2',
      make: 'Mahindra',
      model: 'Thar',
      variant: 'LX 4x4 Hard Top',
      category: 'SUV',
      vehicleType: 'CAR',
      fuelType: 'DIESEL',
      transmission: 'AUTOMATIC',
      seatingCapacity: 4,
      color: 'Napoli Black',
      manufacturingYear: 2024,
      registrationNumber: 'HR-26-DQ-5678',
      hourlyRate: 240.0,
      dailyRate: 3200.0,
      securityDeposit: 5000.0,
      includedKm: 300,
      extraKmRate: 16.0,
      extraHourRate: 240.0,
      rating: 4.9,
      totalReviews: 38,
      totalTrips: 54,
      primaryImageUrl: 'assets/images/Glossy Black Off-Road SUV on White.png',
      images: ['assets/images/Glossy Black Off-Road SUV on White.png'],
      city: 'Delhi NCR',
      locationAddress: 'Cyber Hub Rapid Metro, Gurugram',
      latitude: 28.4950,
      longitude: 77.0895,
      isAvailable: true,
      status: 'APPROVED',
      hostName: 'Rahul Verma',
      hostPhone: '+919876543212',
      isVerified: true,
      description: 'Iconic 4x4 off-road SUV with 4-wheel drive, touchscreen infotainment and all-terrain capabilities.',
    ),
    const VehicleModel(
      id: 'v3',
      make: 'Maruti Suzuki',
      model: 'Ertiga',
      variant: 'ZXi Smart Hybrid',
      category: 'HATCHBACK',
      vehicleType: 'CAR',
      fuelType: 'PETROL',
      transmission: 'MANUAL',
      seatingCapacity: 7,
      color: 'Arctic White',
      manufacturingYear: 2023,
      registrationNumber: 'UP-16-CD-9988',
      hourlyRate: 140.0,
      dailyRate: 1800.0,
      securityDeposit: 2500.0,
      includedKm: 300,
      extraKmRate: 11.0,
      extraHourRate: 140.0,
      rating: 4.7,
      totalReviews: 45,
      totalTrips: 76,
      primaryImageUrl: 'assets/images/White Suzuki MPV Studio Showcase1.png',
      images: ['assets/images/White Suzuki MPV Studio Showcase1.png'],
      city: 'Delhi NCR',
      locationAddress: 'Sector 18 Hub, Noida',
      latitude: 28.5708,
      longitude: 77.3271,
      isAvailable: true,
      status: 'APPROVED',
      hostName: 'Pooja Aggarwal',
      hostPhone: '+919876543213',
      isVerified: true,
      description: 'Spacious 7-seater family cruiser with high fuel efficiency, dual AC and plush seating.',
    ),
    const VehicleModel(
      id: 'v4',
      make: 'KTM',
      model: 'Duke 390',
      variant: 'Gen-3 Orange & Black',
      category: 'BIKE',
      vehicleType: 'TWO_WHEELER',
      fuelType: 'PETROL',
      transmission: 'MANUAL',
      seatingCapacity: 2,
      color: 'Electronic Orange',
      manufacturingYear: 2024,
      registrationNumber: 'DL-04-EF-4321',
      hourlyRate: 110.0,
      dailyRate: 1200.0,
      securityDeposit: 2500.0,
      includedKm: 200,
      extraKmRate: 8.0,
      extraHourRate: 110.0,
      rating: 4.9,
      totalReviews: 42,
      totalTrips: 68,
      primaryImageUrl: 'assets/images/Black and Orange Naked Street Motorcycle.png',
      images: ['assets/images/Black and Orange Naked Street Motorcycle.png'],
      city: 'Delhi NCR',
      locationAddress: 'Saket Metro Station, New Delhi',
      latitude: 28.5204,
      longitude: 77.2132,
      isAvailable: true,
      status: 'APPROVED',
      hostName: 'Amit Kapoor',
      hostPhone: '+919876543214',
      isVerified: true,
      description: 'High-performance naked street bike with quickshifter, cornering ABS and TFT console.',
    ),
    const VehicleModel(
      id: 'v5',
      make: 'Honda',
      model: 'Activa 6G',
      variant: 'Smart Key Deluxe',
      category: 'SCOOTY',
      vehicleType: 'TWO_WHEELER',
      fuelType: 'PETROL',
      transmission: 'AUTOMATIC',
      seatingCapacity: 2,
      color: 'Pastel Blue',
      manufacturingYear: 2024,
      registrationNumber: 'DL-08-GH-7766',
      hourlyRate: 50.0,
      dailyRate: 500.0,
      securityDeposit: 1000.0,
      includedKm: 150,
      extraKmRate: 4.0,
      extraHourRate: 50.0,
      rating: 4.8,
      totalReviews: 52,
      totalTrips: 92,
      primaryImageUrl: 'assets/images/Pastel Blue Modern Scooter Product Shot.png',
      images: ['assets/images/Pastel Blue Modern Scooter Product Shot.png'],
      city: 'Delhi NCR',
      locationAddress: 'Hauz Khas Metro Station, New Delhi',
      latitude: 28.5494,
      longitude: 77.2001,
      isAvailable: true,
      status: 'APPROVED',
      hostName: 'Suresh Kumar',
      hostPhone: '+919876543215',
      isVerified: true,
      description: 'Hassle-free automatic scooter perfect for city errands and daily commutes.',
    ),
  ];

  final Set<String> _savedIds = {'v0', 'v1', 'v4'};

  @override
  Future<List<VehicleModel>> getVehicles({
    String? city,
    String? category,
    String? vehicleType,
    String? fuelType,
    String? transmission,
    double? maxPrice,
    String? sortBy,
    String? searchQuery,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    var list = List<VehicleModel>.from(_vehicles);

    if (city != null && city.isNotEmpty && city != 'All Cities') {
      list = list.where((v) => v.city.toLowerCase().contains(city.toLowerCase())).toList();
    }
    if (category != null && category.isNotEmpty && category != 'ALL') {
      list = list.where((v) => v.category.toUpperCase() == category.toUpperCase()).toList();
    }
    if (vehicleType != null && vehicleType.isNotEmpty && vehicleType != 'ALL') {
      list = list.where((v) => v.vehicleType.toUpperCase() == vehicleType.toUpperCase()).toList();
    }
    if (fuelType != null && fuelType.isNotEmpty) {
      list = list.where((v) => v.fuelType.toUpperCase() == fuelType.toUpperCase()).toList();
    }
    if (transmission != null && transmission.isNotEmpty) {
      list = list.where((v) => v.transmission.toUpperCase() == transmission.toUpperCase()).toList();
    }
    if (maxPrice != null) {
      list = list.where((v) => v.dailyRate <= maxPrice).toList();
    }
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      list = list.where((v) =>
        v.make.toLowerCase().contains(q) ||
        v.model.toLowerCase().contains(q) ||
        v.variant.toLowerCase().contains(q) ||
        v.category.toLowerCase().contains(q)
      ).toList();
    }

    if (sortBy == 'PRICE_LOW_TO_HIGH') {
      list.sort((a, b) => a.dailyRate.compareTo(b.dailyRate));
    } else if (sortBy == 'PRICE_HIGH_TO_LOW') {
      list.sort((a, b) => b.dailyRate.compareTo(a.dailyRate));
    } else if (sortBy == 'RATING') {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return list;
  }

  @override
  Future<VehicleModel> getVehicleById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final v = _vehicles.firstWhere(
      (element) => element.id == id,
      orElse: () => _vehicles.first,
    );
    return v;
  }

  @override
  Future<List<BannerModel>> getBanners() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return const [
      BannerModel(
        id: 'b1',
        title: 'Road Trips Made Simple',
        subtitle: 'Get up to ₹500 off on your first self-drive booking with code COUNTRYFIRST',
        imageUrl: 'assets/banners/car_banner.png',
      ),
      BannerModel(
        id: 'b2',
        title: 'Earn 80% Commercial Net',
        subtitle: 'Turn your idle car or two-wheeler into an income stream today.',
        imageUrl: 'assets/banners/host_banner.png',
      ),
    ];
  }

  @override
  Future<List<VehicleModel>> getSavedVehicles() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _vehicles.where((v) => _savedIds.contains(v.id)).toList();
  }

  @override
  Future<void> toggleSaveVehicle(String vehicleId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (_savedIds.contains(vehicleId)) {
      _savedIds.remove(vehicleId);
    } else {
      _savedIds.add(vehicleId);
    }
  }
}
