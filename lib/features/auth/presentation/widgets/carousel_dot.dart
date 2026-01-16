import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class CarouselDot extends StatelessWidget {
  final bool isActive;

  const CarouselDot({super.key, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: isActive ? 32 : 8,
      decoration: BoxDecoration(
        color: isActive ? AppColors.actionGreen : AppColors.softSlate.withOpacity(0.3),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
