import 'package:flutter/material.dart';
import 'package:prvaapk/consts/app_colors.dart';
import 'package:prvaapk/models/user_model.dart';

/// Bedz koji prikazuje ulogu korisnika (Gost, Korisnik, Administrator).
class RoleBadge extends StatelessWidget {
  const RoleBadge({
    super.key,
    required this.role,
    this.compact = false,
  });

  final UserRole role;
  final bool compact;

  Color get _color {
    switch (role) {
      case UserRole.admin:
        return AppColors.adminBadge;
      case UserRole.user:
        return AppColors.userBadge;
      case UserRole.guest:
        return AppColors.guestBadge;
    }
  }

  IconData get _icon {
    switch (role) {
      case UserRole.admin:
        return Icons.admin_panel_settings_rounded;
      case UserRole.user:
        return Icons.verified_user_rounded;
      case UserRole.guest:
        return Icons.person_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: compact ? 13 : 15, color: _color),
          const SizedBox(width: 5),
          Text(
            role.displayName,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w600,
              color: _color,
            ),
          ),
        ],
      ),
    );
  }
}
