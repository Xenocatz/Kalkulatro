import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PerkLogo extends StatelessWidget {
  const PerkLogo({
    super.key,
    required this.size,
    this.svgAssetPath,
    this.icon,
    this.color = Colors.white,
    this.semanticLabel,
  });

  final double size;
  final String? svgAssetPath;
  final IconData? icon;
  final Color color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (svgAssetPath != null) {
      return SvgPicture.asset(
        svgAssetPath!,
        width: size,
        height: size,
        fit: BoxFit.contain,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        semanticsLabel: semanticLabel,
      );
    }

    if (icon != null) {
      return Icon(icon, color: color, size: size);
    }

    return const SizedBox.shrink();
  }
}
