import 'package:prvaapk/consts/api_endpoints.dart';
import 'package:prvaapk/consts/app_constants.dart';
import 'package:prvaapk/data/mock_data.dart';
import 'package:prvaapk/models/event_model.dart';
import 'package:prvaapk/services/api_client.dart';
import 'package:prvaapk/services/api_exception.dart';

/// Servis za CRUD operacije nad dogadjajima i potvrdu dolaska ("Idem").
class EventService {
  EventService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  static final List<EventModel> mockEvents = MockData.getInitialEvents();

  Future<List<EventModel>> fetchEvents({
    String? search,
    String? categoryId,
    DateTime? date,
  }) async {
    if (AppConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 300));
      return List<EventModel>.from(mockEvents)
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    }

    final queryParams = <String, String>{};
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      queryParams['category'] = categoryId;
    }
    if (date != null) {
      queryParams['date'] = date.toIso8601String();
    }

    final data = await _apiClient.get(
      ApiEndpoints.events,
      queryParams: queryParams,
      auth: false,
    );
    final list = data is List ? data : (data['events'] as List? ?? []);
    return list
        .map((e) => EventModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<EventModel> getEventById(String id) async {
    if (AppConstants.useMockApi) {
      final matches = mockEvents.where((e) => e.id == id);
      if (matches.isEmpty) {
        throw const ApiException(
          message: 'Dogadjaj nije pronadjen.',
          statusCode: 404,
        );
      }
      return matches.first;
    }

    final data = await _apiClient.get(
      ApiEndpoints.eventById(id),
      auth: false,
    ) as Map<String, dynamic>;
    return EventModel.fromJson((data['event'] ?? data) as Map<String, dynamic>);
  }

  Future<EventModel> createEvent(EventModel event) async {
    if (AppConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 400));
      final created = event.copyWith(
        id: 'ev_${DateTime.now().millisecondsSinceEpoch}',
        createdAt: DateTime.now(),
      );
      mockEvents.insert(0, created);
      return created;
    }

    final data = await _apiClient.post(
      ApiEndpoints.events,
      body: event.toJson(),
    ) as Map<String, dynamic>;
    return EventModel.fromJson((data['event'] ?? data) as Map<String, dynamic>);
  }

  Future<EventModel> updateEvent(EventModel event) async {
    if (AppConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 350));
      final index = mockEvents.indexWhere((e) => e.id == event.id);
      if (index == -1) {
        throw const ApiException(
          message: 'Dogadjaj nije pronadjen.',
          statusCode: 404,
        );
      }
      mockEvents[index] = event;
      return event;
    }

    final data = await _apiClient.put(
      ApiEndpoints.eventById(event.id),
      body: event.toJson(),
    ) as Map<String, dynamic>;
    return EventModel.fromJson((data['event'] ?? data) as Map<String, dynamic>);
  }

  Future<void> deleteEvent(String id) async {
    if (AppConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 300));
      mockEvents.removeWhere((e) => e.id == id);
      return;
    }

    await _apiClient.delete(ApiEndpoints.eventById(id));
  }

  Future<EventModel> toggleAttendance({
    required String eventId,
    required String userId,
  }) async {
    if (AppConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 200));
      final index = mockEvents.indexWhere((e) => e.id == eventId);
      if (index == -1) {
        throw const ApiException(
          message: 'Dogadjaj nije pronadjen.',
          statusCode: 404,
        );
      }
      final current = mockEvents[index];
      final updatedAttendees = List<String>.from(current.attendeeIds);
      if (updatedAttendees.contains(userId)) {
        updatedAttendees.remove(userId);
      } else {
        if (current.maxAttendees != null &&
            updatedAttendees.length >= current.maxAttendees!) {
          throw const ApiException(
            message: 'Sva mesta za ovaj dogadjaj su popunjena.',
          );
        }
        updatedAttendees.add(userId);
      }
      final updated = current.copyWith(attendeeIds: updatedAttendees);
      mockEvents[index] = updated;
      return updated;
    }

    final data = await _apiClient.post(ApiEndpoints.toggleAttend(eventId))
        as Map<String, dynamic>;
    return EventModel.fromJson((data['event'] ?? data) as Map<String, dynamic>);
  }
}
