import 'vehicle_model.dart';

abstract class VehicleRepository {
  Future<List<VehicleModel>> getVehicles({
    String? city,
    String? category,
    String? vehicleType,
    String? fuelType,
    String? transmission,
    double? maxPrice,
    String? sortBy,
    String? searchQuery,
  });

  Future<VehicleModel> getVehicleById(String id);

  Future<List<BannerModel>> getBanners();

  Future<List<VehicleModel>> getSavedVehicles();

  Future<void> toggleSaveVehicle(String vehicleId);
}
