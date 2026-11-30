import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class CityPickerSheet extends StatelessWidget {
  final String selectedCity;

  const CityPickerSheet({super.key, required this.selectedCity});

  static const List<Map<String, String>> availableCities = [
    {'name': 'Bengaluru', 'state': 'Karnataka', 'hubs': '4 Hubs (Koramangala, Indiranagar, HSR, Whitefield)'},
    {'name': 'Mumbai', 'state': 'Maharashtra', 'hubs': '3 Hubs (Bandra, Andheri, Powai)'},
    {'name': 'Delhi NCR', 'state': 'Delhi / Gurgaon', 'hubs': '3 Hubs (Connaught Place, Cyber City, Saket)'},
    {'name': 'Pune', 'state': 'Maharashtra', 'hubs': '2 Hubs (Hinjawadi, Viman Nagar)'},
    {'name': 'Hyderabad', 'state': 'Telangana', 'hubs': '2 Hubs (Gachibowli, Jubilee Hills)'},
    {'name': 'Goa', 'state': 'Goa', 'hubs': '2 Hubs (Panaji, Dabolim Airport)'},
  ];

  static Future<String?> show({
    required BuildContext context,
    required String currentCity,
    void Function(String)? onCitySelected,
  }) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (_) => CityPickerSheet(selectedCity: currentCity),
    );
    if (result != null && onCitySelected != null) {
      onCitySelected(result);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Select Rental City',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.darkNavy),
          ),
          const SizedBox(height: 4),
          Text(
            'Explore fleet hubs in key metro regions',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: availableCities.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final city = availableCities[index];
                final isSelected = city['name'] == selectedCity;

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.softOrange : AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.location_city_rounded,
                      color: isSelected ? AppColors.primaryOrange : AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    city['name']!,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppColors.primaryOrange : AppColors.darkNavy,
                    ),
                  ),
                  subtitle: Text(
                    '${city['state']} • ${city['hubs']}',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.primaryOrange)
                      : null,
                  onTap: () => Navigator.pop(context, city['name']),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
