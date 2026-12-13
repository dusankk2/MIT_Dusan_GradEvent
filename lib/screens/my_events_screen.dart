import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:prvaapk/consts/app_colors.dart';
import 'package:prvaapk/consts/app_routes.dart';
import 'package:prvaapk/models/event_model.dart';
import 'package:prvaapk/providers/auth_provider.dart';
import 'package:prvaapk/providers/category_provider.dart';
import 'package:prvaapk/providers/event_provider.dart';
import 'package:prvaapk/widgets/confirm_dialog.dart';
import 'package:prvaapk/widgets/empty_state_widget.dart';
import 'package:prvaapk/widgets/event_card.dart';

/// Ekran sa sopstvenim dogadjajima korisnika i dogadjajima na koje je potvrdio dolazak ("Idem").
class MyEventsScreen extends StatelessWidget {
  const MyEventsScreen({super.key});

  Future<void> _deleteEvent(
    BuildContext context,
    EventModel event,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Obrisi dogadjaj',
      message: 'Da li ste sigurni da zelite da obrisete "${event.title}"?',
      confirmLabel: 'Obrisi',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<EventProvider>().deleteEvent(event.id);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final eventProvider = context.watch<EventProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

    if (auth.isGuest) {
      return Scaffold(
        appBar: AppBar(title: const Text('Moji dogadjaji')),
        body: EmptyStateWidget(
          icon: Icons.lock_outline_rounded,
          title: 'Potrebna je prijava',
          subtitle:
              'Prijavite se da biste videli svoje objavljene dogadjaje i potvrde dolaska.',
          actionLabel: 'Prijavi se',
          onAction: () => context.push(AppRoutes.login),
        ),
      );
    }

    final userId = auth.currentUser!.id;
    final createdEvents = eventProvider.eventsCreatedBy(userId);
    final attendingEvents = eventProvider.eventsAttendedBy(userId);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Moji dogadjaji'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Objavljeni (${createdEvents.length})'),
              Tab(text: 'Idem (${attendingEvents.length})'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.push(AppRoutes.createEvent),
          backgroundColor: AppColors.secondary,
          foregroundColor: Colors.white,
          tooltip: 'Novi dogadjaj',
          child: const Icon(Icons.add_rounded),
        ),
        body: TabBarView(
          children: [
            _buildCreatedTab(
              context,
              createdEvents,
              categoryProvider,
              userId,
            ),
            _buildAttendingTab(
              context,
              attendingEvents,
              categoryProvider,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreatedTab(
    BuildContext context,
    List<EventModel> events,
    CategoryProvider categoryProvider,
    String userId,
  ) {
    if (events.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.campaign_outlined,
        title: 'Niste objavili nijedan dogadjaj',
        subtitle:
            'Kreirajte svoj prvi lokalni dogadjaj i pozovite ljude iz okoline.',
        actionLabel: 'Kreiraj dogadjaj',
        onAction: () => context.push(AppRoutes.createEvent),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: events.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final event = events[index];
        return EventCard(
          event: event,
          category: categoryProvider.findById(event.categoryId),
          isAttending: event.isUserAttending(userId),
          onTap: () => context.push(AppRoutes.eventDetails(event.id)),
          trailingActions: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 19),
                tooltip: 'Izmeni',
                onPressed: () => context.push(AppRoutes.editEvent(event.id)),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: AppColors.error,
                ),
                tooltip: 'Obrisi',
                onPressed: () => _deleteEvent(context, event),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAttendingTab(
    BuildContext context,
    List<EventModel> events,
    CategoryProvider categoryProvider,
  ) {
    if (events.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.event_available_outlined,
        title: 'Nemate potvrdjenih dolazaka',
        subtitle:
            'Istrazite dogadjaje na pocetnoj strani i kliknite "Idem" na one koji vas zanimaju.',
        actionLabel: 'Istrazite dogadjaje',
        onAction: () => context.go(AppRoutes.home),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: events.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final event = events[index];
        return EventCard(
          event: event,
          category: categoryProvider.findById(event.categoryId),
          isAttending: true,
          onTap: () => context.push(AppRoutes.eventDetails(event.id)),
        );
      },
    );
  }
}
