import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:prvaapk/consts/app_colors.dart';
import 'package:prvaapk/consts/app_routes.dart';
import 'package:prvaapk/models/category_model.dart';
import 'package:prvaapk/models/event_model.dart';
import 'package:prvaapk/models/user_model.dart';
import 'package:prvaapk/providers/admin_provider.dart';
import 'package:prvaapk/providers/auth_provider.dart';
import 'package:prvaapk/providers/category_provider.dart';
import 'package:prvaapk/providers/event_provider.dart';
import 'package:prvaapk/utils/date_formatter.dart';
import 'package:prvaapk/utils/validators.dart';
import 'package:prvaapk/widgets/comment_tile.dart';
import 'package:prvaapk/widgets/confirm_dialog.dart';
import 'package:prvaapk/widgets/custom_text_field.dart';
import 'package:prvaapk/widgets/role_badge.dart';

/// Administratorski panel: pregled, korisnici, kategorije, moderacija dogadjaja i komentara.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadDashboardData();
    });
  }

  void _openCategoryDialog(BuildContext context, {CategoryModel? existing}) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    String selectedIcon = existing?.iconName ?? 'event';
    String selectedColor = existing?.colorHex ?? '#2563EB';

    const iconOptions = [
      ('event', 'Dogadjaj'),
      ('music_note', 'Muzika'),
      ('sports_soccer', 'Sport'),
      ('computer', 'Tehnologija'),
      ('palette', 'Kultura'),
      ('school', 'Edukacija'),
      ('restaurant', 'Gastro'),
    ];

    const colorOptions = [
      '#2563EB',
      '#EC4899',
      '#16A34A',
      '#9333EA',
      '#D97706',
      '#EA580C',
    ];

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Nova kategorija' : 'Izmeni kategoriju',
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(
                    controller: nameCtrl,
                    label: 'Naziv kategorije',
                    validator: (v) => AppValidators.requiredField(
                      v,
                      label: 'Naziv kategorije',
                    ),
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    controller: descCtrl,
                    label: 'Opis',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedIcon,
                    decoration: const InputDecoration(labelText: 'Ikonica'),
                    items: iconOptions
                        .map(
                          (item) => DropdownMenuItem<String>(
                            value: item.$1,
                            child: Text(item.$2),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedIcon = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Boja kategorije',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: colorOptions.map((hex) {
                      final color = AppColors.fromHex(hex);
                      final isPicked = selectedColor == hex;
                      return GestureDetector(
                        onTap: () =>
                            setDialogState(() => selectedColor = hex),
                        child: CircleAvatar(
                          radius: 15,
                          backgroundColor: color,
                          child: isPicked
                              ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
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
              style: ElevatedButton.styleFrom(minimumSize: const Size(100, 40)),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final provider = context.read<CategoryProvider>();
                if (existing == null) {
                  await provider.addCategory(
                    CategoryModel(
                      id: '',
                      name: nameCtrl.text.trim(),
                      iconName: selectedIcon,
                      colorHex: selectedColor,
                      description: descCtrl.text.trim(),
                    ),
                  );
                } else {
                  await provider.updateCategory(
                    existing.copyWith(
                      name: nameCtrl.text.trim(),
                      iconName: selectedIcon,
                      colorHex: selectedColor,
                      description: descCtrl.text.trim(),
                    ),
                  );
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Sacuvaj'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final admin = context.watch<AdminProvider>();
    final categories = context.watch<CategoryProvider>();
    final events = context.watch<EventProvider>();

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Panel'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(icon: Icon(Icons.dashboard_outlined), text: 'Pregled'),
              Tab(icon: Icon(Icons.people_outline), text: 'Korisnici'),
              Tab(icon: Icon(Icons.category_outlined), text: 'Kategorije'),
              Tab(icon: Icon(Icons.shield_outlined), text: 'Moderacija'),
            ],
          ),
        ),
        body: admin.isLoading && admin.users.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _buildOverviewTab(admin, categories, events),
                  _buildUsersTab(context, auth, admin),
                  _buildCategoriesTab(context, categories),
                  _buildModerationTab(context, admin, events),
                ],
              ),
      ),
    );
  }

  Widget _buildOverviewTab(
    AdminProvider admin,
    CategoryProvider categories,
    EventProvider events,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: [
            _MetricCard(
              title: 'Korisnici',
              value: '${admin.users.length}',
              icon: Icons.people_alt_rounded,
              color: AppColors.primary,
            ),
            _MetricCard(
              title: 'Dogadjaji',
              value: '${events.events.length}',
              icon: Icons.event_rounded,
              color: AppColors.secondary,
            ),
            _MetricCard(
              title: 'Kategorije',
              value: '${categories.categories.length}',
              icon: Icons.category_rounded,
              color: AppColors.accent,
            ),
            _MetricCard(
              title: 'Komentari',
              value: '${admin.allComments.length}',
              icon: Icons.comment_rounded,
              color: AppColors.adminBadge,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.verified_user_rounded,
              color: AppColors.adminBadge,
            ),
            title: const Text(
              'Status administratorskih ovlascenja',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'Imate pun pristup upravljanju korisnicima, kategorijama i moderaciji svih objava.',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUsersTab(
    BuildContext context,
    AuthProvider auth,
    AdminProvider admin,
  ) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: admin.users.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final user = admin.users[index];
        final isSelf = auth.currentUser?.id == user.id;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: user.isBlocked
                      ? AppColors.error.withValues(alpha: 0.14)
                      : AppColors.primary.withValues(alpha: 0.12),
                  child: Text(
                    user.initials,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color:
                          user.isBlocked ? AppColors.error : AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          RoleBadge(role: user.role, compact: true),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${user.email} • ${user.city}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (user.isBlocked)
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            'BLOKIRAN NALOG',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (!isSelf && user.role != UserRole.admin) ...[
                  IconButton(
                    icon: Icon(
                      user.isBlocked
                          ? Icons.lock_open_rounded
                          : Icons.block_rounded,
                      color: user.isBlocked
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                    tooltip:
                        user.isBlocked ? 'Odblokiraj nalog' : 'Blokiraj nalog',
                    onPressed: () => admin.toggleBlockUser(user.id),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.error,
                    ),
                    tooltip: 'Obrisi nalog',
                    onPressed: () async {
                      final ok = await showConfirmDialog(
                        context,
                        title: 'Obrisi korisnika',
                        message:
                            'Trajno obrisati nalog "${user.name}"?',
                        confirmLabel: 'Obrisi',
                        isDestructive: true,
                      );
                      if (ok) {
                        await admin.deleteUser(user.id);
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoriesTab(
    BuildContext context,
    CategoryProvider categoryProvider,
  ) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCategoryDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Dodaj kategoriju'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemCount: categoryProvider.categories.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final cat = categoryProvider.categories[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: cat.color.withValues(alpha: 0.14),
                child: Icon(cat.icon, color: cat.color),
              ),
              title: Text(
                cat.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                cat.description.isEmpty ? 'Nema opisa' : cat.description,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () =>
                        _openCategoryDialog(context, existing: cat),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.error,
                    ),
                    onPressed: () async {
                      final ok = await showConfirmDialog(
                        context,
                        title: 'Obrisi kategoriju',
                        message: 'Obrisati kategoriju "${cat.name}"?',
                        confirmLabel: 'Obrisi',
                        isDestructive: true,
                      );
                      if (ok) {
                        await categoryProvider.deleteCategory(cat.id);
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildModerationTab(
    BuildContext context,
    AdminProvider admin,
    EventProvider eventProvider,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Svi dogadjaji (moderacija)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        ...eventProvider.events.map(
          (event) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                title: Text(
                  event.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${event.organizerName} • ${DateFormatter.formatEventDateTime(event.dateTime)}',
                ),
                onTap: () => context.push(AppRoutes.eventDetails(event.id)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        event.status == EventStatus.featured
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: AppColors.secondary,
                      ),
                      tooltip: 'Izdvoj dogadjaj',
                      onPressed: () {
                        final nextStatus = event.status == EventStatus.featured
                            ? EventStatus.active
                            : EventStatus.featured;
                        eventProvider.updateEvent(
                          event.copyWith(status: nextStatus),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                      ),
                      tooltip: 'Ukloni dogadjaj',
                      onPressed: () async {
                        final ok = await showConfirmDialog(
                          context,
                          title: 'Ukloni dogadjaj',
                          message:
                              'Administratorski ukloniti "${event.title}"?',
                          confirmLabel: 'Ukloni',
                          isDestructive: true,
                        );
                        if (ok) {
                          await eventProvider.deleteEvent(event.id);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Svi komentari (moderacija)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        if (admin.allComments.isEmpty)
          const Text(
            'Nema komentara za moderaciju.',
            style: TextStyle(color: AppColors.textMuted),
          )
        else
          ...admin.allComments.map(
            (comment) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CommentTile(
                comment: comment,
                canDelete: true,
                onDelete: () => admin.deleteComment(comment.id),
              ),
            ),
          ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 26),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
