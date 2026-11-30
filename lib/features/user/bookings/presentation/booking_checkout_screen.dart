import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/date_time_picker_sheet.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../vehicles/domain/vehicle_model.dart';
import '../../vehicles/presentation/vehicle_providers.dart';
import '../domain/booking_models.dart';
import 'booking_providers.dart';

class BookingCheckoutScreen extends ConsumerStatefulWidget {
  final String vehicleId;

  const BookingCheckoutScreen({super.key, required this.vehicleId});

  @override
  ConsumerState<BookingCheckoutScreen> createState() => _BookingCheckoutScreenState();
}

class _BookingCheckoutScreenState extends ConsumerState<BookingCheckoutScreen> {
  DateTime _startDate = DateTime.now().add(const Duration(hours: 2));
  DateTime _endDate = DateTime.now().add(const Duration(days: 1, hours: 2));
  String _deliveryType = 'HUB_PICKUP';
  final _couponController = TextEditingController();
  String? _appliedCoupon;
  bool _useWallet = false;
  bool _isLoading = false;
  bool _agreedToTerms = true;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _applyCoupon() {
    final code = _couponController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    if (code == 'COUNTRYFIRST') {
      setState(() => _appliedCoupon = code);
      ToastService.showSuccess(context, 'Coupon COUNTRYFIRST applied! Saved ₹500');
    } else {
      ToastService.showError(context, 'Invalid promo code. Try COUNTRYFIRST');
    }
  }

  Future<void> _handleProceedPayment(VehicleModel vehicle, PriceQuoteModel quote) async {
    if (!_agreedToTerms) {
      ToastService.showError(context, 'Please accept the Terms of Service & Cancellation Policy');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final booking = await ref.read(bookingRepositoryProvider).createBooking(
        vehicleId: vehicle.id,
        startDate: _startDate,
        endDate: _endDate,
        deliveryType: _deliveryType,
        couponCode: _appliedCoupon,
        useWallet: _useWallet,
      );

      ref.invalidate(myBookingsProvider);

      if (!mounted) return;
      setState(() => _isLoading = false);

      context.pushReplacement('/user/booking-success', extra: {'booking': booking});
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ToastService.showError(context, 'Payment failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicleAsync = ref.watch(vehicleDetailProvider(widget.vehicleId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Confirm & Pay', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
      ),
      body: vehicleAsync.when(
        data: (vehicle) {
          final quote = PriceQuoteModel.calculate(
            dailyRate: vehicle.dailyRate,
            deposit: vehicle.securityDeposit,
            start: _startDate,
            end: _endDate,
            discount: _appliedCoupon == 'COUNTRYFIRST' ? 500.0 : 0.0,
            walletApplied: _useWallet ? 250.0 : 0.0,
          );

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Vehicle Header Card
                      AppCard(
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: AppColors.softOrange,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                vehicle.vehicleType == 'CAR' ? Icons.directions_car_rounded : Icons.two_wheeler_rounded,
                                color: AppColors.primaryOrange,
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    vehicle.displayName,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.darkNavy),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${vehicle.transmission} • ${vehicle.fuelType} • ${vehicle.city}',
                                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${CurrencyFormatter.format(vehicle.dailyRate)} / day',
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primaryOrange),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Rental Dates Card
                      const Text('Rental Schedule', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                      const SizedBox(height: 8),
                      AppCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  DateTimePickerSheet.show(
                                    context: context,
                                    title: 'Change Pickup Date',
                                    initialDateTime: _startDate,
                                    onDateTimeSelected: (dt) => setState(() => _startDate = dt),
                                  );
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('PICKUP', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
                                    const SizedBox(height: 4),
                                    Text(DateFormatter.formatDate(_startDate), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                                    Text(DateFormatter.formatTime(_startDate), style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                            ),
                            const Icon(Icons.arrow_forward_rounded, color: AppColors.textSecondary, size: 16),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  DateTimePickerSheet.show(
                                    context: context,
                                    title: 'Change Return Date',
                                    initialDateTime: _endDate,
                                    minDateTime: _startDate.add(const Duration(hours: 4)),
                                    onDateTimeSelected: (dt) => setState(() => _endDate = dt),
                                  );
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('RETURN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
                                    const SizedBox(height: 4),
                                    Text(DateFormatter.formatDate(_endDate), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                                    Text(DateFormatter.formatTime(_endDate), style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Delivery Mode
                      const Text('Pickup / Delivery Method', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _deliveryType = 'HUB_PICKUP'),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _deliveryType == 'HUB_PICKUP' ? AppColors.softOrange : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _deliveryType == 'HUB_PICKUP' ? AppColors.primaryOrange : AppColors.borderLight,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Icons.storefront_rounded, color: _deliveryType == 'HUB_PICKUP' ? AppColors.primaryOrange : AppColors.textSecondary),
                                    const SizedBox(height: 6),
                                    const Text('Hub Pickup', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                                    Text('Free from City Hub', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _deliveryType = 'HOME_DELIVERY'),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _deliveryType == 'HOME_DELIVERY' ? AppColors.softOrange : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _deliveryType == 'HOME_DELIVERY' ? AppColors.primaryOrange : AppColors.borderLight,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Icons.local_shipping_rounded, color: _deliveryType == 'HOME_DELIVERY' ? AppColors.primaryOrange : AppColors.textSecondary),
                                    const SizedBox(height: 6),
                                    const Text('Home Delivery', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                                    Text('Delivered to Doorstep', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Promo Code Card
                      const Text('Offers & Promo Code', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                      const SizedBox(height: 8),
                      AppCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _couponController,
                                decoration: const InputDecoration(
                                  hintText: 'Enter promo code (e.g. COUNTRYFIRST)',
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _appliedCoupon != null ? AppColors.successGreen : AppColors.darkNavy,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              ),
                              onPressed: _applyCoupon,
                              child: Text(
                                _appliedCoupon != null ? 'Applied' : 'Apply',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Wallet deduction toggle
                      AppCard(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.account_balance_wallet_rounded, color: AppColors.primaryOrange),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('CountryDrive Wallet', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                                    Text('Available balance: ₹250.00', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ],
                            ),
                            Switch(
                              value: _useWallet,
                              activeThumbColor: AppColors.primaryOrange,
                              onChanged: (val) => setState(() => _useWallet = val),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Price Breakdown
                      const Text('Fare Breakdown', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                      const SizedBox(height: 8),
                      AppCard(
                        child: Column(
                          children: [
                            _FareRow(label: 'Base Rental (${quote.days} Days)', amount: quote.baseRental),
                            _FareRow(label: 'Platform Fee', amount: quote.platformFee),
                            _FareRow(label: 'GST (18%)', amount: quote.gstAmount),
                            _FareRow(label: 'Refundable Security Deposit', amount: quote.securityDeposit),
                            if (quote.couponDiscount > 0)
                              _FareRow(label: 'Coupon Discount', amount: -quote.couponDiscount, isDiscount: true),
                            if (quote.walletDeduction > 0)
                              _FareRow(label: 'Wallet Credits', amount: -quote.walletDeduction, isDiscount: true),
                            const Divider(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total Payable Amount', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.darkNavy)),
                                Text(
                                  CurrencyFormatter.format(quote.totalAmount),
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.primaryOrange),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Terms Agreement
                      Row(
                        children: [
                          Checkbox(
                            value: _agreedToTerms,
                            activeColor: AppColors.primaryOrange,
                            onChanged: (v) => setState(() => _agreedToTerms = v ?? false),
                          ),
                          Expanded(
                            child: Text(
                              'I agree to CountryDrive Rental Terms, Security Deposit Release Policy and Fastag/Challan deduction rules.',
                              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Bottom Pay Button
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: PrimaryButton(
                    title: 'Pay & Confirm ${CurrencyFormatter.format(quote.totalAmount)}',
                    isLoading: _isLoading,
                    onPressed: () => _handleProceedPayment(vehicle, quote),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryOrange)),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _FareRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isDiscount;

  const _FareRow({required this.label, required this.amount, this.isDiscount = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          Text(
            isDiscount ? '- ${CurrencyFormatter.format(amount.abs())}' : CurrencyFormatter.format(amount),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDiscount ? AppColors.successGreen : AppColors.darkNavy,
            ),
          ),
        ],
      ),
    );
  }
}
