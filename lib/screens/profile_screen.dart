import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:prvaapk/consts/app_colors.dart';
import 'package:prvaapk/consts/app_routes.dart';
import 'package:prvaapk/providers/auth_provider.dart';
import 'package:prvaapk/providers/event_provider.dart';
import 'package:prvaapk/utils/validators.dart';
import 'package:prvaapk/widgets/confirm_dialog.dart';
import 'package:prvaapk/widgets/custom_button.dart';
import 'package:prvaapk/widgets/custom_text_field.dart';
import 'package:prvaapk/widgets/empty_state_widget.dart';
import 'package:prvaapk/widgets/role_badge.dart';

/// Ekran korisnickog profila sa uredjivanjem podataka i odjavom.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _openEditDialog(BuildContext context, AuthProvider auth) {
    final user = auth.currentUser;
    if (user == null) return;

    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: user.name);
    final cityCtrl = TextEditingController(text: user.city);
    final bioCtrl = TextEditingController(text: user.bio);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Uredi profil'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: nameCtrl,
                  label: 'Ime i prezime',
                  validator: (v) =>
                      AppValidators.minLength(v, 3, label: 'Ime i prezime'),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: cityCtrl,
                  label: 'Grad',
                  validator: (v) =>
                      AppValidators.requiredField(v, label: 'Grad'),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: bioCtrl,
                  label: 'Kratka biografija',
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Otkazi'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(110, 40)),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final ok = await auth.updateProfile(
                name: nameCtrl.text,
                city: cityCtrl.text,
                bio: bioCtrl.text,
              );
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
                if (ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profil je uspesno sacuvan.')),
                  );
                }
              }
            },
            child: const Text('Sacuvaj'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context, AuthProvider auth) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Odjava',
      message: 'Da li ste sigurni da zelite da se odjavite sa naloga?',
      confirmLabel: 'Odjavi se',
    );
    if (!confirmed || !context.mounted) return;
    await auth.logout();
    if (context.mounted) {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final events = context.watch<EventProvider>();

    if (auth.isGuest) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: EmptyStateWidget(
          icon: Icons.account_circle_outlined,
          title: 'Niste prijavljeni',
          subtitle:
              'Prijavite se ili registrujte nalog da biste pratili svoje dogadjaje i uredili profil.',
          actionLabel: 'Prijavi se',
          onAction: () => context.push(AppRoutes.login),
        ),
      );
    }

    final user = auth.currentUser!;
    final createdCount = events.eventsCreatedBy(user.id).length;
    final attendingCount = events.eventsAttendedBy(user.id).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Moj profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Uredi profil',
            onPressed: () => _openEditDialog(context, auth),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                    child: Text(
                      user.initials,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  RoleBadge(role: user.role),
                  if (user.bio.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      user.bio,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.location_city_rounded,
                        size: 16,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        user.city,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Objavljeno',
                  value: '$createdCount',
                  icon: Icons.campaign_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Idem na',
                  value: '$attendingCount',
                  icon: Icons.check_circle_outline_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          CustomButton(
            label: 'Uredi podatke profila',
            icon: Icons.edit_rounded,
            variant: CustomButtonVariant.outlined,
            onPressed: () => _openEditDialog(context, auth),
          ),
          if (auth.isAdmin) ...[
            const SizedBox(height: 12),
            CustomButton(
              label: 'Otvori Admin panel',
              icon: Icons.admin_panel_settings_rounded,
              onPressed: () => context.go(AppRoutes.admin),
            ),
          ],
          const SizedBox(height: 12),
          CustomButton(
            label: 'Odjavi se',
            icon: Icons.logout_rounded,
            variant: CustomButtonVariant.danger,
            onPressed: () => _handleLogout(context, auth),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
