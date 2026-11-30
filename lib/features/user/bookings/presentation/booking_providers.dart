import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/network/dio_client.dart';
import '../data/mock_booking_repository.dart';
import '../data/remote_booking_repository.dart';
import '../domain/booking_models.dart';
import '../domain/booking_repository.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  if (EnvConfig.useMockRepositories) {
    return MockBookingRepository();
  }
  return RemoteBookingRepository(ref.watch(dioClientProvider));
});

final myBookingsProvider = FutureProvider<List<BookingModel>>((ref) {
  return ref.watch(bookingRepositoryProvider).getMyBookings();
});

final bookingDetailProvider = FutureProvider.family<BookingModel, String>((ref, id) {
  return ref.watch(bookingRepositoryProvider).getBookingDetails(id);
});
