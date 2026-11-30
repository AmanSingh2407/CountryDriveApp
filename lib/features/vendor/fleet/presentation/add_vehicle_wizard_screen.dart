import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';

class AddVehicleWizardScreen extends ConsumerStatefulWidget {
  const AddVehicleWizardScreen({super.key});

  @override
  ConsumerState<AddVehicleWizardScreen> createState() => _AddVehicleWizardScreenState();
}

class _AddVehicleWizardScreenState extends ConsumerState<AddVehicleWizardScreen> {
  int _currentStep = 0;

  // Step 1: Basics
  final _makeController = TextEditingController(text: 'Hyundai');
  final _modelController = TextEditingController(text: 'Venue');
  final _variantController = TextEditingController(text: 'SX Plus');
  String _vehicleType = 'CAR';
  String _category = 'SUV';
  String _fuelType = 'PETROL';
  String _transmission = 'AUTOMATIC';
  final _seatsController = TextEditingController(text: '5');
  final _yearController = TextEditingController(text: '2023');

  // Step 2: Location
  final _cityController = TextEditingController(text: 'Delhi NCR');
  final _addressController = TextEditingController(text: 'Saket Metro Hub, New Delhi');
  final _pincodeController = TextEditingController(text: '110017');

  // Step 3: Registration & Legal
  final _regNumberController = TextEditingController(text: 'DL-01-XY-9999');
  final _chassisController = TextEditingController(text: 'MA3EHB21SZ0012984');
  final _fastagController = TextEditingController(text: 'NETC-TAG-88219');
  final _insuranceExpiryController = TextEditingController(text: '15/12/2025');

  // Step 4: Pricing
  final _dailyRateController = TextEditingController(text: '2200');
  final _hourlyRateController = TextEditingController(text: '160');
  final _securityDepositController = TextEditingController(text: '3000');
  final _includedKmController = TextEditingController(text: '300');
  final _extraKmController = TextEditingController(text: '12');

  // Step 5: Docs
  final Map<String, bool> _docs = {
    'Vehicle Photos (Exterior 4 sides)': true,
    'RC Front & Back': true,
    'Comprehensive Insurance Policy': true,
    'Pollution Certificate (PUC)': true,
  };

  bool _isSubmitting = false;

  @override
  void dispose() {
    _makeController.dispose();
    _modelController.dispose();
    _variantController.dispose();
    _seatsController.dispose();
    _yearController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _pincodeController.dispose();
    _regNumberController.dispose();
    _chassisController.dispose();
    _fastagController.dispose();
    _insuranceExpiryController.dispose();
    _dailyRateController.dispose();
    _hourlyRateController.dispose();
    _securityDepositController.dispose();
    _includedKmController.dispose();
    _extraKmController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 4) {
      setState(() => _currentStep += 1);
    } else {
      _handleSubmit();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    }
  }

  Future<void> _handleSubmit() async {
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    ToastService.showSuccess(
      context,
      'Vehicle listing submitted for review! You will be notified within 24 hours.',
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Add Vehicle to Fleet', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
      ),
      body: Column(
        children: [
          // Step Progress Indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: Row(
              children: List.generate(5, (index) {
                final isPassed = index <= _currentStep;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 4,
                    decoration: BoxDecoration(
                      color: isPassed ? AppColors.primaryOrange : AppColors.borderLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
          ),

          // Form Steps
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _buildCurrentStepContent(),
            ),
          ),

          // Bottom Action Bar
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
            child: Row(
              children: [
                if (_currentStep > 0) ...[
                  Expanded(
                    child: SecondaryButton(
                      title: 'Back',
                      onPressed: _prevStep,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                    title: _currentStep == 4 ? 'Submit Vehicle' : 'Next Step',
                    isLoading: _isSubmitting,
                    onPressed: _nextStep,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Step 1 of 5: Vehicle Basics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
            const SizedBox(height: 4),
            Text('Enter vehicle make, model and category details', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Vehicle Type', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                            const SizedBox(height: 4),
                            DropdownButtonFormField<String>(
                              initialValue: _vehicleType,
                              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                              items: const [
                                DropdownMenuItem(value: 'CAR', child: Text('Car')),
                                DropdownMenuItem(value: 'TWO_WHEELER', child: Text('Two-Wheeler')),
                              ],
                              onChanged: (v) => setState(() => _vehicleType = v!),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Category', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                            const SizedBox(height: 4),
                            DropdownButtonFormField<String>(
                              initialValue: _category,
                              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                              items: const [
                                DropdownMenuItem(value: 'SUV', child: Text('SUV')),
                                DropdownMenuItem(value: 'SEDAN', child: Text('Sedan')),
                                DropdownMenuItem(value: 'HATCHBACK', child: Text('Hatchback')),
                                DropdownMenuItem(value: 'BIKE', child: Text('Bike')),
                                DropdownMenuItem(value: 'SCOOTY', child: Text('Scooty')),
                              ],
                              onChanged: (v) => setState(() => _category = v!),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Brand / Make', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  TextField(controller: _makeController, decoration: const InputDecoration(hintText: 'e.g. Hyundai, Tata, Mahindra')),
                  const SizedBox(height: 12),
                  const Text('Model & Variant', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  TextField(controller: _modelController, decoration: const InputDecoration(hintText: 'e.g. Creta, Swift, Nexon EV')),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Fuel Type', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                            const SizedBox(height: 4),
                            DropdownButtonFormField<String>(
                              initialValue: _fuelType,
                              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                              items: const [
                                DropdownMenuItem(value: 'PETROL', child: Text('Petrol')),
                                DropdownMenuItem(value: 'DIESEL', child: Text('Diesel')),
                                DropdownMenuItem(value: 'ELECTRIC', child: Text('Electric')),
                                DropdownMenuItem(value: 'CNG', child: Text('CNG')),
                              ],
                              onChanged: (v) => setState(() => _fuelType = v!),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Transmission', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                            const SizedBox(height: 4),
                            DropdownButtonFormField<String>(
                              initialValue: _transmission,
                              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                              items: const [
                                DropdownMenuItem(value: 'MANUAL', child: Text('Manual')),
                                DropdownMenuItem(value: 'AUTOMATIC', child: Text('Automatic')),
                              ],
                              onChanged: (v) => setState(() => _transmission = v!),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );

      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Step 2 of 5: Pickup Location & Hub', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
            const SizedBox(height: 4),
            Text('Where customers will pick up and return the vehicle', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('City / Operating Region', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  TextField(controller: _cityController, decoration: const InputDecoration(hintText: 'e.g. Delhi NCR')),
                  const SizedBox(height: 12),
                  const Text('Hub Pickup Address', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  TextField(controller: _addressController, maxLines: 2, decoration: const InputDecoration(hintText: 'Street / Metro station nearby...')),
                  const SizedBox(height: 12),
                  const Text('Pincode', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  TextField(controller: _pincodeController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'e.g. 110001')),
                ],
              ),
            ),
          ],
        );

      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Step 3 of 5: Registration & Legal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
            const SizedBox(height: 4),
            Text('Official RTO details and policy expiry dates', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Registration Number (Number Plate)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  TextField(controller: _regNumberController, decoration: const InputDecoration(hintText: 'DL-01-AB-1234')),
                  const SizedBox(height: 12),
                  const Text('Chassis Number', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  TextField(controller: _chassisController, decoration: const InputDecoration(hintText: 'Full 17-digit VIN / Chassis number')),
                  const SizedBox(height: 12),
                  const Text('Fastag Tag ID (For automated tolls)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  TextField(controller: _fastagController, decoration: const InputDecoration(hintText: 'NETC-TAG-...')),
                  const SizedBox(height: 12),
                  const Text('Insurance Expiry Date', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  TextField(controller: _insuranceExpiryController, decoration: const InputDecoration(hintText: 'DD/MM/YYYY')),
                ],
              ),
            ),
          ],
        );

      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Step 4 of 5: Pricing & Security Deposit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
            const SizedBox(height: 4),
            Text('Set your daily rate and deposit. You keep 80% Net of every booking.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Daily Rental Rate (₹)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  TextField(controller: _dailyRateController, keyboardType: TextInputType.number, decoration: const InputDecoration(prefixText: '₹ ')),
                  const SizedBox(height: 12),
                  const Text('Hourly Rate (₹)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  TextField(controller: _hourlyRateController, keyboardType: TextInputType.number, decoration: const InputDecoration(prefixText: '₹ ')),
                  const SizedBox(height: 12),
                  const Text('Refundable Security Deposit (₹)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  TextField(controller: _securityDepositController, keyboardType: TextInputType.number, decoration: const InputDecoration(prefixText: '₹ ')),
                  const SizedBox(height: 12),
                  const Text('Included Kilometers (per day)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  TextField(controller: _includedKmController, keyboardType: TextInputType.number, decoration: const InputDecoration(suffixText: 'km')),
                ],
              ),
            ),
          ],
        );

      case 4:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Step 5 of 5: Photos & Documents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
            const SizedBox(height: 4),
            Text('Upload proof documents to get instant admin approval', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            ..._docs.entries.map((e) {
              return AppCard(
                margin: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: AppColors.successGreen, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.darkNavy)),
                    ),
                    const Text('Attached', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.successGreen)),
                  ],
                ),
              );
            }),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
