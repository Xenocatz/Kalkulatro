import 'package:flutter/material.dart';

class MathMark extends StatelessWidget {
  const MathMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    const strokeColor = Color(0xFF7C97D1);

    return SizedBox(
      width: size * 1.18,
      height: size * 1.18,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: Offset(-size * 0.16, size * 0.02),
            child: Transform.rotate(
              angle: 0.79,
              child: Container(
                width: size * 0.56,
                height: size * 0.56,
                decoration: BoxDecoration(
                  border: Border.all(color: strokeColor, width: 8),
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(size * 0.18, -size * 0.05),
            child: Transform.rotate(
              angle: 0.79,
              child: Container(
                width: size * 0.68,
                height: size * 0.68,
                decoration: BoxDecoration(
                  border: Border.all(color: strokeColor, width: 8),
                ),
              ),
            ),
          ),
          Positioned(
            right: size * 0.12,
            top: size * 0.22,
            child: Icon(
              Icons.close_rounded,
              size: size * 0.22,
              color: strokeColor,
            ),
          ),
          Positioned(
            right: size * 0.25,
            bottom: size * 0.11,
            child: Container(
              width: size * 0.16,
              height: size * 0.045,
              decoration: BoxDecoration(
                color: strokeColor,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
