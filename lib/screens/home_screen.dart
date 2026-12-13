import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:prvaapk/consts/app_colors.dart';
import 'package:prvaapk/consts/app_routes.dart';
import 'package:prvaapk/providers/auth_provider.dart';
import 'package:prvaapk/providers/category_provider.dart';
import 'package:prvaapk/providers/event_provider.dart';
import 'package:prvaapk/utils/date_formatter.dart';
import 'package:prvaapk/widgets/app_logo.dart';
import 'package:prvaapk/widgets/category_chip.dart';
import 'package:prvaapk/widgets/empty_state_widget.dart';
import 'package:prvaapk/widgets/event_card.dart';
import 'package:prvaapk/widgets/role_badge.dart';

/// Pocetni ekran aplikacije: pregled, pretraga i filtriranje dogadjaja.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomDate(BuildContext context) async {
    final eventProvider = context.read<EventProvider>();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: eventProvider.customDate ?? now,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      eventProvider.setDateFilter(EventDateFilter.custom, customDate: picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final eventProvider = context.watch<EventProvider>();
    final filteredEvents = eventProvider.filteredEvents;

    return Scaffold(
      appBar: AppBar(
        title: const AppLogo(size: 34),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: auth.isGuest
                ? TextButton.icon(
                    onPressed: () => context.push(AppRoutes.login),
                    icon: const Icon(Icons.login_rounded, size: 18),
                    label: const Text('Prijava'),
                  )
                : RoleBadge(role: auth.currentRole, compact: true),
          ),
        ],
      ),
      floatingActionButton: auth.isAuthenticated
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.createEvent),
              backgroundColor: AppColors.secondary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Novi dogadjaj'),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            eventProvider.loadEvents(),
            categoryProvider.loadCategories(),
          ]);
        },
        child: CustomScrollView(
          slivers: [
            if (auth.isGuest)
              SliverToBoxAdapter(
                child: _GuestBanner(
                  onLoginTap: () => context.push(AppRoutes.login),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: eventProvider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Pretrazi dogadjaje, lokaciju ili grad...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              eventProvider.setSearchQuery('');
                            },
                          )
                        : null,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 46,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categoryProvider.categories.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return CategoryChip(
                        label: 'Sve',
                        isSelected: eventProvider.selectedCategoryId == null,
                        onTap: () => eventProvider.setCategoryFilter(null),
                      );
                    }
                    final category = categoryProvider.categories[index - 1];
                    return CategoryChip(
                      label: category.name,
                      category: category,
                      isSelected:
                          eventProvider.selectedCategoryId == category.id,
                      onTap: () =>
                          eventProvider.setCategoryFilter(category.id),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final filter in [
                        EventDateFilter.all,
                        EventDateFilter.today,
                        EventDateFilter.thisWeek,
                        EventDateFilter.thisMonth,
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(filter.label),
                            selected: eventProvider.dateFilter == filter,
                            onSelected: (_) =>
                                eventProvider.setDateFilter(filter),
                          ),
                        ),
                      ActionChip(
                        avatar: const Icon(
                          Icons.calendar_today_rounded,
                          size: 16,
                        ),
                        label: Text(
                          eventProvider.dateFilter == EventDateFilter.custom &&
                                  eventProvider.customDate != null
                              ? DateFormatter.formatDate(
                                  eventProvider.customDate!,
                                )
                              : 'Izaberi datum',
                        ),
                        backgroundColor:
                            eventProvider.dateFilter == EventDateFilter.custom
                                ? AppColors.primary.withValues(alpha: 0.14)
                                : null,
                        onPressed: () => _pickCustomDate(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Predstojeci dogadjaji (${filteredEvents.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (eventProvider.hasActiveFilters)
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          eventProvider.clearFilters();
                        },
                        child: const Text('Resetuj filtere'),
                      ),
                  ],
                ),
              ),
            ),
            if (eventProvider.isLoading && filteredEvents.isEmpty)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filteredEvents.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyStateWidget(
                  icon: Icons.event_busy_rounded,
                  title: 'Nema pronadjenih dogadjaja',
                  subtitle:
                      'Pokusajte sa drugacijom pretragom ili resetujte aktivne filtere.',
                  actionLabel: eventProvider.hasActiveFilters
                      ? 'Prikazi sve dogadjaje'
                      : null,
                  onAction: eventProvider.hasActiveFilters
                      ? () {
                          _searchController.clear();
                          eventProvider.clearFilters();
                        }
                      : null,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                sliver: SliverList.separated(
                  itemCount: filteredEvents.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final event = filteredEvents[index];
                    final category =
                        categoryProvider.findById(event.categoryId);
                    final isAttending =
                        event.isUserAttending(auth.currentUser?.id);
                    return EventCard(
                      event: event,
                      category: category,
                      isAttending: isAttending,
                      onTap: () =>
                          context.push(AppRoutes.eventDetails(event.id)),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GuestBanner extends StatelessWidget {
  const _GuestBanner({required this.onLoginTap});

  final VoidCallback onLoginTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.08),
            AppColors.secondary.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.explore_rounded, color: AppColors.primary, size: 28),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pregledate kao gost',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Prijavite se da objavite dogadjaj, potvrdite dolazak i komentarisete.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onLoginTap,
            child: const Text('Prijavi se'),
          ),
        ],
      ),
    );
  }
}
