import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../user/bookings/presentation/booking_providers.dart';

class DigitalInspectionScreen extends ConsumerStatefulWidget {
  final String bookingId;
  final String inspectionType; // 'PICKUP' or 'RETURN'

  const DigitalInspectionScreen({
    super.key,
    required this.bookingId,
    required this.inspectionType,
  });

  @override
  ConsumerState<DigitalInspectionScreen> createState() => _DigitalInspectionScreenState();
}

class _DigitalInspectionScreenState extends ConsumerState<DigitalInspectionScreen> {
  final _odometerController = TextEditingController(text: '14250');
  double _fuelLevel = 80.0;
  final _notesController = TextEditingController();

  // 6 photo slots
  final Map<String, bool> _photoSlots = {
    'Front View': true,
    'Rear View': true,
    'Left Side': true,
    'Right Side': true,
    'Dashboard & Odo': true,
    'Interior Seats': true,
  };

  bool _hasDamage = false;
  String _damageSeverity = 'MINOR';
  final _damageDescController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _odometerController.dispose();
    _notesController.dispose();
    _damageDescController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final odo = int.tryParse(_odometerController.text.trim());
    if (odo == null || odo < 0) {
      ToastService.showError(context, 'Please enter a valid odometer reading');
      return;
    }

    final missingPhotos = _photoSlots.entries.where((e) => !e.value).toList();
    if (missingPhotos.isNotEmpty) {
      ToastService.showError(context, 'All 6 inspection photos are mandatory');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await ref.read(bookingRepositoryProvider).submitInspection(
        bookingId: widget.bookingId,
        inspectionType: widget.inspectionType,
        odometerReading: odo,
        fuelPercent: _fuelLevel.toInt(),
        photoUrls: ['mock_url_front.jpg', 'mock_url_rear.jpg', 'mock_url_left.jpg', 'mock_url_right.jpg', 'mock_url_dash.jpg', 'mock_url_seats.jpg'],
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        damageReport: _hasDamage
            ? {
                'severity': _damageSeverity,
                'description': _damageDescController.text.trim(),
              }
            : null,
      );

      ref.invalidate(myBookingsProvider);

      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ToastService.showSuccess(
        context,
        widget.inspectionType == 'PICKUP' ? 'Pickup handover completed! Have a safe trip.' : 'Return handover completed! Deposit release initiated.',
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ToastService.showError(context, 'Submission failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPickup = widget.inspectionType == 'PICKUP';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          isPickup ? 'Pickup Inspection (Handover)' : 'Return Inspection',
          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Notice
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.softOrange,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primaryOrange.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_rounded, color: AppColors.primaryOrange, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isPickup
                          ? 'Take clear live photos of all 6 sides before starting the engine to protect your security deposit.'
                          : 'Verify fuel level, odometer and document any minor scratch to initiate instant deposit release.',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.darkNavy),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 6 Mandatory Camera Photos Grid
            const Text('Mandatory Photos (6 Angles)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.95,
              ),
              itemCount: _photoSlots.length,
              itemBuilder: (context, index) {
                final entry = _photoSlots.entries.elementAt(index);
                final captured = entry.value;

                return GestureDetector(
                  onTap: () {
                    setState(() => _photoSlots[entry.key] = !captured);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: captured ? AppColors.successGreen.withValues(alpha: 0.08) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: captured ? AppColors.successGreen : AppColors.borderLight,
                        width: captured ? 1.5 : 1.0,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          captured ? Icons.check_circle_rounded : Icons.camera_alt_outlined,
                          color: captured ? AppColors.successGreen : AppColors.primaryOrange,
                          size: 28,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          entry.key,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: captured ? AppColors.successGreen : AppColors.darkNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // Odometer & Fuel
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Odometer Reading (KM)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _odometerController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'e.g. 14250',
                      prefixIcon: Icon(Icons.speed_rounded, color: AppColors.primaryOrange),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Fuel Level (%)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                      Text('${_fuelLevel.toInt()}%', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.primaryOrange)),
                    ],
                  ),
                  Slider(
                    value: _fuelLevel,
                    min: 0,
                    max: 100,
                    divisions: 20,
                    activeColor: AppColors.primaryOrange,
                    onChanged: (v) => setState(() => _fuelLevel = v),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Damage Reporting (For Return)
            if (!isPickup) ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Report New Damage / Scratch', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                        Switch(
                          value: _hasDamage,
                          activeThumbColor: AppColors.primaryOrange,
                          onChanged: (v) => setState(() => _hasDamage = v),
                        ),
                      ],
                    ),
                    if (_hasDamage) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: ['MINOR', 'MODERATE', 'MAJOR'].map((sev) {
                          final isSel = _damageSeverity == sev;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(sev),
                              selected: isSel,
                              selectedColor: AppColors.primaryOrange,
                              labelStyle: TextStyle(color: isSel ? Colors.white : AppColors.darkNavy, fontWeight: FontWeight.w700, fontSize: 11),
                              onSelected: (_) => setState(() => _damageSeverity = sev),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _damageDescController,
                        decoration: const InputDecoration(
                          hintText: 'Describe damage area (e.g. front left bumper scratch)...',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Submit Button
            PrimaryButton(
              title: isPickup ? 'Confirm & Start Rental Trip' : 'Submit Return & Release Deposit',
              isLoading: _isSubmitting,
              onPressed: _handleSubmit,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
