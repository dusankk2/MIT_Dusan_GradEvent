import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:prvaapk/consts/app_colors.dart';
import 'package:prvaapk/consts/app_routes.dart';
import 'package:prvaapk/models/event_model.dart';
import 'package:prvaapk/models/weather_model.dart';
import 'package:prvaapk/providers/auth_provider.dart';
import 'package:prvaapk/providers/category_provider.dart';
import 'package:prvaapk/providers/comment_provider.dart';
import 'package:prvaapk/providers/event_provider.dart';
import 'package:prvaapk/services/weather_service.dart';
import 'package:prvaapk/utils/date_formatter.dart';
import 'package:prvaapk/widgets/comment_tile.dart';
import 'package:prvaapk/widgets/confirm_dialog.dart';
import 'package:prvaapk/widgets/custom_button.dart';
import 'package:prvaapk/widgets/empty_state_widget.dart';
import 'package:prvaapk/widgets/weather_forecast_card.dart';

/// Ekran detalja dogadjaja sa vremenskom prognozom, RSVP ("Idem") i komentarima.
class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({super.key, required this.eventId});

  final String eventId;

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final TextEditingController _commentController = TextEditingController();
  WeatherForecast? _forecast;
  bool _loadingWeather = true;
  bool _submittingRsvp = false;
  bool _submittingComment = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitialData());
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final event = context.read<EventProvider>().findById(widget.eventId);
    if (event == null) return;

    final commentProvider = context.read<CommentProvider>();
    final weatherService = context.read<WeatherService>();

    await Future.wait([
      commentProvider.loadComments(event.id),
      weatherService
          .getForecastForEvent(
            latitude: event.latitude,
            longitude: event.longitude,
            eventDate: event.dateTime,
          )
          .then((result) {
        if (mounted) {
          setState(() {
            _forecast = result;
            _loadingWeather = false;
          });
        }
      }),
    ]);
  }

  Future<void> _handleRsvp(EventModel event) async {
    final auth = context.read<AuthProvider>();
    if (auth.isGuest) {
      _promptLogin('Prijavite se da biste potvrdili dolazak na dogadjaj.');
      return;
    }

    setState(() => _submittingRsvp = true);
    final eventProvider = context.read<EventProvider>();
    final ok = await eventProvider.toggleAttendance(
      eventId: event.id,
      userId: auth.currentUser!.id,
    );
    if (!mounted) return;
    setState(() => _submittingRsvp = false);

    if (!ok && eventProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(eventProvider.errorMessage!)),
      );
    }
  }

  Future<void> _handleAddComment(EventModel event) async {
    final auth = context.read<AuthProvider>();
    if (auth.isGuest) {
      _promptLogin('Prijavite se da biste ostavili komentar.');
      return;
    }

    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    setState(() => _submittingComment = true);
    final ok = await context.read<CommentProvider>().addComment(
          eventId: event.id,
          authorId: auth.currentUser!.id,
          authorName: auth.currentUser!.name,
          authorRole: auth.currentUser!.role.apiValue,
          content: text,
        );
    if (!mounted) return;
    setState(() => _submittingComment = false);

    if (ok) {
      _commentController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  Future<void> _handleDeleteEvent(EventModel event) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Obrisi dogadjaj',
      message: 'Da li ste sigurni da zelite da obrisete "${event.title}"?',
      confirmLabel: 'Obrisi',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final ok = await context.read<EventProvider>().deleteEvent(event.id);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dogadjaj je uspesno obrisan.')),
      );
      context.pop();
    }
  }

  void _promptLogin(String message) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Potrebna je prijava'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Kasnije'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.push(AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(120, 40)),
            child: const Text('Prijavi se'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final eventProvider = context.watch<EventProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final commentProvider = context.watch<CommentProvider>();

    final event = eventProvider.findById(widget.eventId);
    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalji dogadjaja')),
        body: EmptyStateWidget(
          icon: Icons.error_outline_rounded,
          title: 'Dogadjaj nije pronadjen',
          subtitle: 'Moguce je da je dogadjaj uklonjen od strane organizatora.',
          actionLabel: 'Nazad na pocetnu',
          onAction: () => context.go(AppRoutes.home),
        ),
      );
    }

    final category = categoryProvider.findById(event.categoryId);
    final isOwner = auth.currentUser?.id == event.organizerId;
    final canManage = isOwner || auth.isAdmin;
    final isAttending = event.isUserAttending(auth.currentUser?.id);
    final comments = commentProvider.commentsForEvent(event.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalji dogadjaja'),
        actions: [
          if (canManage) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Izmeni dogadjaj',
              onPressed: () => context.push(AppRoutes.editEvent(event.id)),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.error),
              tooltip: 'Obrisi dogadjaj',
              onPressed: () => _handleDeleteEvent(event),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _buildCoverHeader(event, category?.color ?? AppColors.primary),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      avatar: Icon(
                        category?.icon ?? Icons.event_rounded,
                        size: 16,
                        color: category?.color ?? AppColors.primary,
                      ),
                      label: Text(event.categoryName),
                    ),
                    Chip(
                      avatar: const Icon(Icons.people_outline_rounded,
                          size: 16),
                      label: Text(
                        event.maxAttendees != null
                            ? '${event.attendeesCount}/${event.maxAttendees} ucesnika'
                            : '${event.attendeesCount} dolazi',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  event.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 16),
                _InfoRow(
                  icon: Icons.calendar_month_rounded,
                  title: 'Datum i vreme',
                  subtitle: DateFormatter.formatEventDateTime(event.dateTime),
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  icon: Icons.location_on_rounded,
                  title: 'Lokacija',
                  subtitle: '${event.address}, ${event.city}',
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  icon: Icons.person_outline_rounded,
                  title: 'Organizator',
                  subtitle: event.organizerName,
                ),
                const SizedBox(height: 20),
                WeatherForecastCard(
                  forecast: _forecast,
                  isLoading: _loadingWeather,
                  isOutdoor: event.isOutdoor,
                ),
                const SizedBox(height: 20),
                const Text(
                  'O dogadjaju',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  event.description,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                CustomButton(
                  label: isAttending
                      ? 'Potvrdjeno (Idem) • Otkazi'
                      : 'Potvrdi dolazak ("Idem")',
                  icon: isAttending
                      ? Icons.check_circle_rounded
                      : Icons.event_available_rounded,
                  variant: isAttending
                      ? CustomButtonVariant.outlined
                      : CustomButtonVariant.secondary,
                  isLoading: _submittingRsvp,
                  onPressed: () => _handleRsvp(event),
                ),
                const SizedBox(height: 28),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Komentari (${comments.length})',
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                _buildCommentComposer(auth, event),
                const SizedBox(height: 16),
                if (commentProvider.isLoading && comments.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (comments.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'Jos uvek nema komentara. Budite prvi koji ce ostaviti utisak ili pitanje.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: comments.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final comment = comments[index];
                      final canDeleteComment = auth.isAdmin ||
                          auth.currentUser?.id == comment.authorId;
                      return CommentTile(
                        comment: comment,
                        canDelete: canDeleteComment,
                        onDelete: () => commentProvider.deleteComment(
                          commentId: comment.id,
                          eventId: event.id,
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoverHeader(EventModel event, Color fallbackColor) {
    return SizedBox(
      height: 220,
      width: double.infinity,
      child: event.imageUrl != null && event.imageUrl!.isNotEmpty
          ? Image.network(
              event.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: fallbackColor.withValues(alpha: 0.2),
                child: Icon(Icons.event_rounded,
                    size: 64, color: fallbackColor),
              ),
            )
          : Container(
              color: fallbackColor.withValues(alpha: 0.2),
              child:
                  Icon(Icons.event_rounded, size: 64, color: fallbackColor),
            ),
    );
  }

  Widget _buildCommentComposer(AuthProvider auth, EventModel event) {
    if (auth.isGuest) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Prijavite se da biste mogli da pisete komentare.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () => context.push(AppRoutes.login),
              child: const Text('Prijava'),
            ),
          ],
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: TextField(
            controller: _commentController,
            minLines: 1,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Napisite komentar ili pitanje za organizatora...',
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          onPressed: _submittingComment ? null : () => _handleAddComment(event),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(48, 48),
          ),
          icon: _submittingComment
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.send_rounded),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 14.5,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
