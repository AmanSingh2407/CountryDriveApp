import 'package:flutter/material.dart';
import '../../features/user/vehicles/domain/vehicle_model.dart';

class VehicleCard extends StatelessWidget {
  final VehicleModel vehicle;
  final VoidCallback onTap;
  final String? badgeText;
  final Color? badgeColor;
  final double? width;
  final bool isCompact;

  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.onTap,
    this.badgeText,
    this.badgeColor,
    this.width,
    this.isCompact = false,
  });

  String _formatRate() {
    if (vehicle.hourlyRate > 0) {
      return '₹${vehicle.hourlyRate.toInt()}/hour';
    }
    return '₹${vehicle.dailyRate.toInt()}/day';
  }

  String _formatTransmission() {
    if (vehicle.transmission.isEmpty) return 'Automatic';
    final t = vehicle.transmission.toUpperCase();
    if (t == 'AUTOMATIC' || t == 'AUTO') return 'Automatic';
    if (t == 'MANUAL') return 'Manual';
    return t[0] + t.substring(1).toLowerCase();
  }

  String _formatFuel() {
    if (vehicle.fuelType.isEmpty) return 'Petrol';
    final f = vehicle.fuelType.trim();
    return f[0].toUpperCase() + f.substring(1).toLowerCase();
  }

  String _getFeatureTag() {
    if (vehicle.vehicleType == 'TWO_WHEELER') {
      if (vehicle.category.toUpperCase() == 'BIKE') return 'Sports / Commute';
      return 'City Commute';
    }
    if (vehicle.category.toUpperCase() == 'SUV') {
      return 'Road Trip / 4x4';
    }
    if (vehicle.category.toUpperCase() == 'SEDAN') {
      return 'Luxury / Comfort';
    }
    if (vehicle.seatingCapacity > 0) {
      return '${vehicle.seatingCapacity} Seater';
    }
    return 'Verified Fleet';
  }

  Widget _buildVehicleImage() {
    final imagePath = vehicle.primaryImageUrl;

    if (imagePath.startsWith('assets/')) {
      return Image.asset(
        imagePath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            vehicle.vehicleType == 'CAR' ? Icons.directions_car_rounded : Icons.two_wheeler_rounded,
            size: isCompact ? 60 : 80,
            color: const Color(0xFFFF7900),
          );
        },
      );
    } else if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            vehicle.vehicleType == 'CAR' ? Icons.directions_car_rounded : Icons.two_wheeler_rounded,
            size: isCompact ? 60 : 80,
            color: const Color(0xFFFF7900),
          );
        },
      );
    }

    return Icon(
      vehicle.vehicleType == 'CAR' ? Icons.directions_car_rounded : Icons.two_wheeler_rounded,
      size: isCompact ? 60 : 80,
      color: const Color(0xFFFF7900),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic badge: custom text, or "Popular" if rating >= 4.8, or "Top Pick" if totalTrips > 20, or null
    final tag = badgeText ??
        (vehicle.rating >= 4.8
            ? 'Popular'
            : (vehicle.totalTrips > 20 ? 'Top Pick' : null));

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isCompact ? 18 : 22),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(isCompact ? 18 : 22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(isCompact ? 18 : 22),
          child: Padding(
            padding: EdgeInsets.all(isCompact ? 12 : 16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final hasBoundedHeight = constraints.hasBoundedHeight;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Vehicle Image directly on the card with top-right Popular badge (NO extra inner boxes)
                    SizedBox(
                      height: isCompact ? 110 : 155,
                      child: Stack(
                        children: [
                          // Vehicle cutout image centered directly in the card
                          Positioned.fill(
                            child: Center(
                              child: _buildVehicleImage(),
                            ),
                          ),

                          // Green "Popular" Pill Badge
                          if (tag != null)
                            Positioned(
                              top: 0,
                              right: 0,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isCompact ? 8 : 12,
                                  vertical: isCompact ? 2.5 : 4,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeColor ?? const Color(0xFF10B981),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x2610B981),
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: isCompact ? 9.5 : 11,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    SizedBox(height: isCompact ? 8 : 12),

                    // 2. Title
                    Text(
                      vehicle.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isCompact ? 14 : 18,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF0F172A),
                        letterSpacing: -0.3,
                      ),
                    ),

                    const SizedBox(height: 2),

                    // 3. Price (Green)
                    Text(
                      _formatRate(),
                      style: TextStyle(
                        fontSize: isCompact ? 13.5 : 16,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF059669),
                      ),
                    ),

                    SizedBox(height: isCompact ? 6 : 10),

                    // 4. Bullet Specs
                    _BulletItem(
                      text: _formatTransmission(),
                      isCompact: isCompact,
                    ),
                    SizedBox(height: isCompact ? 2.5 : 4),
                    _BulletItem(
                      text: _formatFuel(),
                      isCompact: isCompact,
                    ),
                    SizedBox(height: isCompact ? 2.5 : 4),
                    _BulletItem(
                      text: _getFeatureTag(),
                      isCompact: isCompact,
                    ),

                    // Push Book Now button to the lower bottom of the card
                    if (hasBoundedHeight)
                      const Spacer()
                    else
                      SizedBox(height: isCompact ? 12 : 16),

                    // 5. Orange Glossy Gradient "Book Now →" Button
                    Container(
                      height: isCompact ? 36 : 46,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFFFFA53B),
                            Color(0xFFFF6F00),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(isCompact ? 10 : 14),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x40FF6F00),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Book Now',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: isCompact ? 12 : 15,
                                letterSpacing: 0.2,
                              ),
                            ),
                            SizedBox(width: isCompact ? 4 : 6),
                            Text(
                              '→',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: isCompact ? 14 : 17,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _BulletItem extends StatelessWidget {
  final String text;
  final bool isCompact;

  const _BulletItem({
    required this.text,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: isCompact ? 4 : 5,
          height: isCompact ? 4 : 5,
          decoration: const BoxDecoration(
            color: Color(0xFF334155),
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: isCompact ? 6 : 8),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isCompact ? 11 : 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF334155),
            ),
          ),
        ),
      ],
    );
  }
}
