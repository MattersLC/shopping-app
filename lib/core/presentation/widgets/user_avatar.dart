import 'package:flutter/material.dart';
import 'package:shopping_list_app/core/theme/app_colors.dart';

class UserAvatar extends StatelessWidget {
  final String? name;
  final String? lastName;
  final double radius;
  final Color? backgroundColor;
  final Color? textColor;
  final double? fontSize;

  const UserAvatar({
    super.key,
    this.name,
    this.lastName,
    this.radius = 20,
    this.backgroundColor,
    this.textColor,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? AppColors.actionGreen;
    final txtColor = textColor ?? AppColors.darkBackground;
    final fSize = fontSize;

    final initialName = (name?.isNotEmpty == true) ? name![0] : "U";
    final initialLast = (lastName?.isNotEmpty == true) ? lastName![0] : "";
    final initials = "$initialName$initialLast".toUpperCase();

    return CircleAvatar(
      radius: radius,
      backgroundColor: bgColor,
      child: Text(
        initials,
        style: TextStyle(
          color: txtColor,
          fontSize: fSize,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
