import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/network/dio_client.dart';
import '../data/mock_vehicle_repository.dart';
import '../data/remote_vehicle_repository.dart';
import '../domain/vehicle_model.dart';
import '../domain/vehicle_repository.dart';

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  if (EnvConfig.useMockRepositories) {
    return MockVehicleRepository();
  }
  return RemoteVehicleRepository(ref.watch(dioClientProvider));
});

final bannersProvider = FutureProvider<List<BannerModel>>((ref) {
  return ref.watch(vehicleRepositoryProvider).getBanners();
});

final vehiclesFilterProvider = StateProvider<VehicleFilterState>((ref) {
  return const VehicleFilterState();
});

class VehicleFilterState {
  final String city;
  final String vehicleType;
  final String category;
  final String? fuelType;
  final String? transmission;
  final double? maxPrice;
  final String sortBy;
  final String searchQuery;

  const VehicleFilterState({
    this.city = 'All Cities',
    this.vehicleType = 'ALL',
    this.category = 'ALL',
    this.fuelType,
    this.transmission,
    this.maxPrice,
    this.sortBy = 'RATING',
    this.searchQuery = '',
  });

  VehicleFilterState copyWith({
    String? city,
    String? vehicleType,
    String? category,
    String? fuelType,
    String? transmission,
    double? maxPrice,
    String? sortBy,
    String? searchQuery,
  }) {
    return VehicleFilterState(
      city: city ?? this.city,
      vehicleType: vehicleType ?? this.vehicleType,
      category: category ?? this.category,
      fuelType: fuelType ?? this.fuelType,
      transmission: transmission ?? this.transmission,
      maxPrice: maxPrice ?? this.maxPrice,
      sortBy: sortBy ?? this.sortBy,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

final vehiclesListProvider = FutureProvider<List<VehicleModel>>((ref) {
  final filter = ref.watch(vehiclesFilterProvider);
  return ref.watch(vehicleRepositoryProvider).getVehicles(
    city: filter.city,
    vehicleType: filter.vehicleType,
    category: filter.category,
    fuelType: filter.fuelType,
    transmission: filter.transmission,
    maxPrice: filter.maxPrice,
    sortBy: filter.sortBy,
    searchQuery: filter.searchQuery,
  );
});

final savedVehiclesProvider = FutureProvider<List<VehicleModel>>((ref) {
  return ref.watch(vehicleRepositoryProvider).getSavedVehicles();
});

final vehicleDetailProvider = FutureProvider.family<VehicleModel, String>((ref, id) {
  return ref.watch(vehicleRepositoryProvider).getVehicleById(id);
});
