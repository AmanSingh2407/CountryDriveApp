import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';

class VendorEarningsScreen extends StatefulWidget {
  const VendorEarningsScreen({super.key});

  @override
  State<VendorEarningsScreen> createState() => _VendorEarningsScreenState();
}

class _VendorEarningsScreenState extends State<VendorEarningsScreen> {
  String _selectedPeriod = 'THIS_MONTH';

  @override
  Widget build(BuildContext context) {
    const grossRevenue = 60625.0;
    const platformFee = 12125.0; // 20%
    const ownerNet = 48500.0; // 80%

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Earnings & Revenue', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Period Filter Chips
            Row(
              children: [
                _PeriodChip(title: 'This Week', isSelected: _selectedPeriod == 'THIS_WEEK', onTap: () => setState(() => _selectedPeriod = 'THIS_WEEK')),
                const SizedBox(width: 8),
                _PeriodChip(title: 'This Month', isSelected: _selectedPeriod == 'THIS_MONTH', onTap: () => setState(() => _selectedPeriod = 'THIS_MONTH')),
                const SizedBox(width: 8),
                _PeriodChip(title: 'Year to Date', isSelected: _selectedPeriod == 'YTD', onTap: () => setState(() => _selectedPeriod = 'YTD')),
              ],
            ),
            const SizedBox(height: 16),

            // Revenue Split Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('80/20 Commercial Split Breakdown', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Owner Net Share (80%)', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          const SizedBox(height: 2),
                          Text(
                            CurrencyFormatter.format(ownerNet),
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.successGreen),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('CountryDrive Fee (20%)', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          const SizedBox(height: 2),
                          Text(
                            CurrencyFormatter.format(platformFee),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Row(
                      children: [
                        Expanded(flex: 8, child: Container(height: 10, color: AppColors.successGreen)),
                        Expanded(flex: 2, child: Container(height: 10, color: AppColors.primaryOrange)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Gross Customer Bookings', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                      Text(CurrencyFormatter.format(grossRevenue), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Completed Booking Earnings List
            const Text('Earnings per Completed Rental', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
            const SizedBox(height: 12),

            _BookingEarningTile(
              bookingNumber: 'CD-2024-8501',
              vehicle: 'Maruti Suzuki Swift (UP-16-CD-9988)',
              gross: 3000.0,
              net: 2400.0,
              date: '22 Nov 2024',
            ),
            _BookingEarningTile(
              bookingNumber: 'CD-2024-8219',
              vehicle: 'Hyundai Creta (DL-01-AB-1234)',
              gross: 4800.0,
              net: 3840.0,
              date: '18 Nov 2024',
            ),
            _BookingEarningTile(
              bookingNumber: 'CD-2024-7890',
              vehicle: 'Tata Nexon EV (HR-26-DQ-5678)',
              gross: 5200.0,
              net: 4160.0,
              date: '14 Nov 2024',
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodChip({required this.title, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.darkNavy : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? AppColors.darkNavy : AppColors.borderLight),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : AppColors.darkNavy,
          ),
        ),
      ),
    );
  }
}

class _BookingEarningTile extends StatelessWidget {
  final String bookingNumber;
  final String vehicle;
  final double gross;
  final double net;
  final String date;

  const _BookingEarningTile({
    required this.bookingNumber,
    required this.vehicle,
    required this.gross,
    required this.net,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(bookingNumber, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.darkNavy)),
              Text(date, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 4),
          Text(vehicle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const Divider(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Gross: ${CurrencyFormatter.format(gross)}', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              Text('Net Earning: ${CurrencyFormatter.format(net)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.successGreen)),
            ],
          ),
        ],
      ),
    );
  }
}
