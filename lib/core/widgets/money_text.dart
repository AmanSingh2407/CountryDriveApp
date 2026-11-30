import 'package:flutter/material.dart';
import 'package:country_drive/core/theme/app_colors.dart';
import 'package:country_drive/core/utils/currency_formatter.dart';

class MoneyText extends StatelessWidget {
  final num amount;
  final TextStyle? style;
  final String? suffix;
  final Color? color;
  final double fontSize;
  final FontWeight fontWeight;

  const MoneyText(
    this.amount, {
    super.key,
    this.style,
    this.suffix,
    this.color,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w800,
  });

  @override
  Widget build(BuildContext context) {
    final text = CurrencyFormatter.format(amount);
    final effectiveStyle = style ??
        TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color ?? AppColors.primaryOrange,
        );

    if (suffix != null) {
      return Text(
        '$text$suffix',
        style: effectiveStyle,
      );
    }

    return Text(
      text,
      style: effectiveStyle,
    );
  }
}
