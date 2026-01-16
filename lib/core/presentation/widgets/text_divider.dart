import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class TextDivider extends StatelessWidget {
  final String text;

  const TextDivider({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: AppColors.softSlate.withValues(alpha: 0.3))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            text,
            style: const TextStyle(color: AppColors.softSlate, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(child: Divider(color: AppColors.softSlate.withValues(alpha: 0.3))),
      ],
    );
  }
}
