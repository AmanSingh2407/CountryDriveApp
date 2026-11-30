import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../domain/vehicle_model.dart';
import '../domain/vehicle_repository.dart';

class RemoteVehicleRepository implements VehicleRepository {
  final DioClient _dioClient;

  RemoteVehicleRepository(this._dioClient);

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
    final queryParams = <String, dynamic>{};
    if (city != null && city.isNotEmpty) queryParams['city'] = city;
    if (category != null && category.isNotEmpty) queryParams['category'] = category;
    if (vehicleType != null && vehicleType.isNotEmpty) queryParams['vehicleType'] = vehicleType;
    if (fuelType != null && fuelType.isNotEmpty) queryParams['fuelType'] = fuelType;
    if (transmission != null && transmission.isNotEmpty) queryParams['transmission'] = transmission;
    if (maxPrice != null) queryParams['maxPrice'] = maxPrice;
    if (sortBy != null) queryParams['sortBy'] = sortBy;
    if (searchQuery != null && searchQuery.isNotEmpty) queryParams['q'] = searchQuery;

    final response = await _dioClient.get(
      ApiEndpoints.vehicles,
      queryParameters: queryParams,
    );

    final rawData = response.data;
    List<dynamic> items = [];
    if (rawData is List) {
      items = rawData;
    } else if (rawData is Map) {
      if (rawData['data'] is List) {
        items = rawData['data'];
      } else if (rawData['data'] is Map && rawData['data']['items'] is List) {
        items = rawData['data']['items'];
      } else if (rawData['items'] is List) {
        items = rawData['items'];
      }
    }

    return items.map((e) => VehicleModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  @override
  Future<VehicleModel> getVehicleById(String id) async {
    final response = await _dioClient.get('${ApiEndpoints.vehicles}/$id');
    final rawData = response.data;
    Map<String, dynamic> item = {};
    if (rawData is Map) {
      if (rawData['data'] is Map) {
        item = Map<String, dynamic>.from(rawData['data']);
      } else {
        item = Map<String, dynamic>.from(rawData);
      }
    }
    return VehicleModel.fromJson(item);
  }

  @override
  Future<List<BannerModel>> getBanners() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.banners);
      final rawData = response.data;
      List<dynamic> items = [];
      if (rawData is List) {
        items = rawData;
      } else if (rawData is Map) {
        if (rawData['data'] is List) {
          items = rawData['data'];
        } else if (rawData['items'] is List) {
          items = rawData['items'];
        }
      }
      return items.map((e) => BannerModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      // Fallback banner
      return const [
        BannerModel(
          id: 'default_banner',
          title: 'Self-Drive Vehicle Rental',
          subtitle: 'Verified cars and two-wheelers across India with zero surge pricing.',
          imageUrl: 'assets/banners/car_banner.png',
        ),
      ];
    }
  }

  @override
  Future<List<VehicleModel>> getSavedVehicles() async {
    final response = await _dioClient.get(ApiEndpoints.wishlist);
    final rawData = response.data;
    List<dynamic> items = [];
    if (rawData is List) {
      items = rawData;
    } else if (rawData is Map && rawData['data'] is List) {
      items = rawData['data'];
    }
    return items.map((e) => VehicleModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  @override
  Future<void> toggleSaveVehicle(String vehicleId) async {
    await _dioClient.post('${ApiEndpoints.wishlist}/$vehicleId');
  }
}
