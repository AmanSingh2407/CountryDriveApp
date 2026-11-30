import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../explore/presentation/user_explore_screen.dart';
import '../../home/presentation/user_home_screen.dart';
import '../../bookings/presentation/user_bookings_screen.dart';
import '../../profile/presentation/user_profile_screen.dart';
import '../../vehicles/presentation/user_wishlist_screen.dart';

class UserShellScreen extends StatefulWidget {
  final int initialIndex;

  const UserShellScreen({super.key, this.initialIndex = 0});

  @override
  State<UserShellScreen> createState() => _UserShellScreenState();
}

class _UserShellScreenState extends State<UserShellScreen> {
  late int _currentIndex;

  final List<Widget> _pages = const [
    UserHomeScreen(),
    UserExploreScreen(),
    UserBookingsScreen(),
    UserWishlistScreen(),
    UserProfileScreen(),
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
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.directions_car_rounded), label: 'Explore'),
          BottomNavigationBarItem(icon: Icon(Icons.confirmation_number_rounded), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_rounded), label: 'Saved'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
