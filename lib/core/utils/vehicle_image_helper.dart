import 'package:flutter/material.dart';

class VehicleImageHelper {
  /// Resolves an asset image path based on explicit URL, make, model, or vehicle category.
  static String resolveAssetImage({
    String? primaryImageUrl,
    List<String>? images,
    String? make,
    String? model,
    String? vehicleType,
  }) {
    if (primaryImageUrl != null &&
        primaryImageUrl.isNotEmpty &&
        primaryImageUrl.startsWith('assets/')) {
      return primaryImageUrl;
    }
    if (images != null && images.isNotEmpty && images.first.startsWith('assets/')) {
      return images.first;
    }

    final m = (model ?? '').toLowerCase();
    final mk = (make ?? '').toLowerCase();
    final isTwoWheeler = vehicleType == 'TWO_WHEELER' ||
        vehicleType == 'BIKE' ||
        vehicleType == 'SCOOTER';

    if (m.contains('creta') || mk.contains('hyundai')) {
      return 'assets/images/White Modern SUV Studio Render.png';
    } else if (m.contains('thar') || mk.contains('mahindra')) {
      return 'assets/images/Glossy Black Off-Road SUV on White.png';
    } else if (m.contains('ertiga') || mk.contains('suzuki')) {
      return 'assets/images/White Suzuki MPV Studio Showcase1.png';
    } else if (m.contains('innova') || mk.contains('toyota')) {
      return 'assets/images/Glossy Black Toyota SUV Studio Shot1.png';
    } else if (m.contains('duke') ||
        m.contains('ktm') ||
        m.contains('hunter') ||
        m.contains('bullet') ||
        m.contains('royal enfield') ||
        m.contains('pulsar')) {
      return 'assets/images/Black and Orange Naked Street Motorcycle.png';
    } else if (m.contains('jupiter') ||
        m.contains('tvs') ||
        m.contains('activa') ||
        m.contains('ola') ||
        isTwoWheeler) {
      return 'assets/images/Modern White Scooter Product Render.png';
    } else {
      return 'assets/images/White Modern SUV Studio Render.png';
    }
  }

  /// Builds a clean studio thumbnail card with fallback logic.
  static Widget buildThumbnail({
    required String? imageUrl,
    required String vehicleType,
    String? make,
    String? model,
    double width = 84,
    double height = 68,
    double borderRadius = 14,
    Color backgroundColor = const Color(0xFFF8FAFC),
    Color borderColor = const Color(0xFFE2E8F0),
    EdgeInsetsGeometry padding = const EdgeInsets.all(6),
  }) {
    final resolved = resolveAssetImage(
      primaryImageUrl: imageUrl,
      make: make,
      model: model,
      vehicleType: vehicleType,
    );

    final isCar = vehicleType != 'TWO_WHEELER';
    final fallbackAsset = isCar
        ? 'assets/images/White Modern SUV Studio Render.png'
        : 'assets/images/Modern White Scooter Product Render.png';

    Widget imageContent;
    if (resolved.startsWith('assets/')) {
      imageContent = Image.asset(
        resolved,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Image.asset(fallbackAsset, fit: BoxFit.contain),
      );
    } else if (resolved.startsWith('http')) {
      imageContent = Image.network(
        resolved,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Image.asset(fallbackAsset, fit: BoxFit.contain),
      );
    } else {
      imageContent = Image.asset(fallbackAsset, fit: BoxFit.contain);
    }

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Center(child: imageContent),
    );
  }
}
