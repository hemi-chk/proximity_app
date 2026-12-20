import 'package:flutter/material.dart';

import 'package:proximity_app/core/theme/app_theme.dart';
import 'package:proximity_app/features/auth/domain/entities/user_entity.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, this.radius = 20});

  final UserEntity? user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final photo = user?.photoUrl;
    final source = user?.displayName ?? user?.email ?? '?';
    final initial = source.isEmpty ? '?' : source[0].toUpperCase();

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.warningSoft,
      foregroundImage: photo != null ? NetworkImage(photo) : null,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: radius * 0.8,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}