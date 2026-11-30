import 'package:flutter_test/flutter_test.dart';
import 'package:country_drive/core/models/user_role.dart';
import 'package:country_drive/core/models/user_session.dart';
import 'package:country_drive/features/user/bookings/domain/booking_models.dart';
import 'package:country_drive/features/user/vehicles/domain/vehicle_model.dart';

void main() {
  group('PriceQuoteModel & Business Rules', () {
    test('Calculates base fare, 18% GST and 99 platform fee correctly', () {
      final start = DateTime(2025, 1, 1, 10, 0);
      final end = DateTime(2025, 1, 2, 10, 0); // Exactly 1 day

      final quote = PriceQuoteModel.calculate(
        dailyRate: 2000.0,
        deposit: 3000.0,
        start: start,
        end: end,
      );

      expect(quote.days, 1);
      expect(quote.baseRental, 2000.0);
      expect(quote.platformFee, 99.0);
      // Taxable = 2000 + 99 = 2099; GST = 2099 * 0.18 = 377.82
      expect(quote.gstAmount, closeTo(377.82, 0.01));
      expect(quote.securityDeposit, 3000.0);
      // Total = 2099 + 377.82 + 3000 = 5476.82
      expect(quote.totalAmount, closeTo(5476.82, 0.01));
    });

    test('Applies promo code discount and wallet deduction correctly', () {
      final start = DateTime(2025, 1, 1, 10, 0);
      final end = DateTime(2025, 1, 3, 10, 0); // 2 days

      final quote = PriceQuoteModel.calculate(
        dailyRate: 1500.0,
        deposit: 2000.0,
        start: start,
        end: end,
        discount: 500.0,
        walletApplied: 250.0,
      );

      expect(quote.days, 2);
      expect(quote.baseRental, 3000.0);
      expect(quote.couponDiscount, 500.0);
      expect(quote.walletDeduction, 250.0);
      expect(quote.totalAmount, greaterThan(0));
    });
  });

  group('UserRole & Session Parsing', () {
    test('Correctly maps customer and host roles', () {
      expect(UserRole.fromString('customer'), UserRole.customer);
      expect(UserRole.fromString('host'), UserRole.host);
      expect(UserRole.fromString('vendor'), UserRole.host);
      expect(UserRole.fromString('unknown'), UserRole.customer);
    });

    test('Defensively parses user session json', () {
      final json = {
        'id': 'u123',
        'phone': '9876543210',
        'role': 'HOST',
        'profile': {'name': 'Host Partner'},
      };

      final session = UserSession.fromJson(json);
      expect(session.id, 'u123');
      expect(session.phone, '9876543210');
      expect(session.role, UserRole.host);
      expect(session.name, 'Host Partner');
    });
  });

  group('VehicleModel Parsing', () {
    test('Constructs vehicle display name and sets defaults', () {
      final vehicle = VehicleModel.fromJson({
        'id': 'v99',
        'make': 'Mahindra',
        'model': 'Thar',
        'variant': 'LX 4x4',
        'dailyRate': '3500',
        'securityDeposit': '5000',
      });

      expect(vehicle.displayName, 'Mahindra Thar LX 4x4');
      expect(vehicle.dailyRate, 3500.0);
      expect(vehicle.securityDeposit, 5000.0);
      expect(vehicle.isAvailable, true);
    });
  });
}
