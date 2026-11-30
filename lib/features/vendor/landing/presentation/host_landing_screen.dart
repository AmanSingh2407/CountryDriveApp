import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/primary_button.dart';

class HostLandingScreen extends StatefulWidget {
  const HostLandingScreen({super.key});

  @override
  State<HostLandingScreen> createState() => _HostLandingScreenState();
}

class _HostLandingScreenState extends State<HostLandingScreen> {
  String _selectedCategory = 'SUV';
  double _daysPerMonth = 18.0;

  double get _estimatedEarnings {
    double daily = 2500.0;
    if (_selectedCategory == 'HATCHBACK') daily = 1400.0;
    if (_selectedCategory == 'SEDAN') daily = 1800.0;
    if (_selectedCategory == 'SUV') daily = 2500.0;
    if (_selectedCategory == 'SCOOTY') daily = 500.0;
    if (_selectedCategory == 'BIKE') daily = 900.0;

    // 80% Net revenue to Host
    return daily * _daysPerMonth * 0.80;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Host with CountryDrive', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Pitch
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.darkNavy, Color(0xFF1E3A5F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.successGreen,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('80% NET REVENUE SHARE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Turn Your Idle Vehicle Into Passive Income',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, height: 1.2),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Verified renters, guaranteed damage insurance protection, and weekly direct bank settlements.',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Earnings Calculator Card
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Earnings Calculator', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                  const SizedBox(height: 4),
                  Text('Select vehicle category & availability:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 14),

                  // Category Selector Chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['SUV', 'SEDAN', 'HATCHBACK', 'BIKE', 'SCOOTY'].map((cat) {
                      final isSel = _selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: isSel,
                        selectedColor: AppColors.primaryOrange,
                        labelStyle: TextStyle(
                          color: isSel ? Colors.white : AppColors.darkNavy,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Days Available per Month', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.darkNavy)),
                      Text('${_daysPerMonth.toInt()} Days', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primaryOrange, fontSize: 14)),
                    ],
                  ),
                  Slider(
                    value: _daysPerMonth,
                    min: 4,
                    max: 30,
                    divisions: 26,
                    activeColor: AppColors.primaryOrange,
                    onChanged: (val) => setState(() => _daysPerMonth = val),
                  ),

                  const Divider(height: 24),

                  // Estimated Monthly Earnings Callout
                  Center(
                    child: Column(
                      children: [
                        Text('Estimated Host Net Earnings', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(
                          '${CurrencyFormatter.format(_estimatedEarnings)} / mo',
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.successGreen),
                        ),
                        const SizedBox(height: 2),
                        Text('Calculated after 20% platform commission', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 4-Step Process
            const Text('How Host Partnering Works', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
            const SizedBox(height: 12),
            const _StepTile(step: '1', title: 'List Your Vehicle', description: 'Upload RC, insurance and photos in our 5-step wizard.'),
            const _StepTile(step: '2', title: 'Get Verified', description: 'Our fleet team verifies vehicle physical condition & documents.'),
            const _StepTile(step: '3', title: 'Receive Bookings', description: 'Verified customers book and pick up with digital inspection.'),
            const _StepTile(step: '4', title: 'Get Paid 80% Net', description: 'Direct bank transfer payout on completion with UTR tracking.'),

            const SizedBox(height: 24),

            PrimaryButton(
              title: 'Start Listing Your Vehicle',
              onPressed: () {
                context.push(AppRoutes.vendorAddVehicle);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  final String step;
  final String title;
  final String description;

  const _StepTile({required this.step, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.softOrange,
            child: Text(step, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primaryOrange, fontSize: 13)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.darkNavy)),
                const SizedBox(height: 2),
                Text(description, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
