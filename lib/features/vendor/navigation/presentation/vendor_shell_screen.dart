import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../bookings/presentation/vendor_bookings_screen.dart';
import '../../dashboard/presentation/vendor_dashboard_screen.dart';
import '../../earnings/presentation/vendor_earnings_screen.dart';
import '../../fleet/presentation/vendor_vehicles_screen.dart';
import 'vendor_more_menu_screen.dart';

class VendorShellScreen extends StatefulWidget {
  final int initialIndex;

  const VendorShellScreen({super.key, this.initialIndex = 0});

  @override
  State<VendorShellScreen> createState() => _VendorShellScreenState();
}

class _VendorShellScreenState extends State<VendorShellScreen> {
  late int _currentIndex;

  final List<Widget> _pages = const [
    VendorDashboardScreen(),
    VendorVehiclesScreen(),
    VendorBookingsScreen(),
    VendorEarningsScreen(),
    VendorMoreMenuScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryOrange,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.directions_car_rounded), label: 'Vehicles'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_rounded), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_rounded), label: 'Earnings'),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz_rounded), label: 'More'),
        ],
      ),
    );
  }
}
