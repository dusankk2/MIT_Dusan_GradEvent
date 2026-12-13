import 'package:flutter/foundation.dart';
import 'package:prvaapk/models/event_model.dart';
import 'package:prvaapk/services/api_exception.dart';
import 'package:prvaapk/services/event_service.dart';
import 'package:prvaapk/utils/date_formatter.dart';

/// Filteri datuma na pocetnom ekranu.
enum EventDateFilter {
  all,
  today,
  thisWeek,
  thisMonth,
  custom;

  String get label {
    switch (this) {
      case EventDateFilter.all:
        return 'Svi datumi';
      case EventDateFilter.today:
        return 'Danas';
      case EventDateFilter.thisWeek:
        return 'Ovih 7 dana';
      case EventDateFilter.thisMonth:
        return 'Ovaj mesec';
      case EventDateFilter.custom:
        return 'Izabrani dan';
    }
  }
}

/// Upravljanje stanjem dogadjaja, pretrage, filtera i RSVP ("Idem").
class EventProvider extends ChangeNotifier {
  EventProvider({required EventService eventService})
      : _eventService = eventService;

  final EventService _eventService;

  List<EventModel> _events = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  String? _selectedCategoryId;
  EventDateFilter _dateFilter = EventDateFilter.all;
  DateTime? _customDate;

  List<EventModel> get events => List.unmodifiable(_events);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get searchQuery => _searchQuery;
  String? get selectedCategoryId => _selectedCategoryId;
  EventDateFilter get dateFilter => _dateFilter;
  DateTime? get customDate => _customDate;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategoryId != null ||
      _dateFilter != EventDateFilter.all;

  List<EventModel> get filteredEvents {
    final now = DateTime.now();
    final query = _searchQuery.trim().toLowerCase();

    return _events.where((event) {
      if (query.isNotEmpty) {
        final matchesTitle = event.title.toLowerCase().contains(query);
        final matchesAddress = event.address.toLowerCase().contains(query);
        final matchesCity = event.city.toLowerCase().contains(query);
        final matchesCategory =
            event.categoryName.toLowerCase().contains(query);
        if (!matchesTitle &&
            !matchesAddress &&
            !matchesCity &&
            !matchesCategory) {
          return false;
        }
      }

      if (_selectedCategoryId != null &&
          event.categoryId != _selectedCategoryId) {
        return false;
      }

      switch (_dateFilter) {
        case EventDateFilter.all:
          break;
        case EventDateFilter.today:
          if (!DateFormatter.isSameDay(event.dateTime, now)) return false;
          break;
        case EventDateFilter.thisWeek:
          final startOfToday = DateTime(now.year, now.month, now.day);
          final weekEnd = startOfToday.add(const Duration(days: 7));
          if (event.dateTime.isBefore(startOfToday) ||
              event.dateTime.isAfter(weekEnd)) {
            return false;
          }
          break;
        case EventDateFilter.thisMonth:
          if (event.dateTime.year != now.year ||
              event.dateTime.month != now.month) {
            return false;
          }
          break;
        case EventDateFilter.custom:
          if (_customDate != null &&
              !DateFormatter.isSameDay(event.dateTime, _customDate!)) {
            return false;
          }
          break;
      }

      return true;
    }).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  List<EventModel> eventsCreatedBy(String userId) {
    return _events.where((e) => e.organizerId == userId).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  List<EventModel> eventsAttendedBy(String userId) {
    return _events.where((e) => e.attendeeIds.contains(userId)).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  EventModel? findById(String id) {
    for (final event in _events) {
      if (event.id == id) return event;
    }
    return null;
  }

  Future<void> loadEvents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _events = await _eventService.fetchEvents();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Greska pri ucitavanju dogadjaja.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setDateFilter(EventDateFilter filter, {DateTime? customDate}) {
    _dateFilter = filter;
    _customDate = filter == EventDateFilter.custom ? customDate : null;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategoryId = null;
    _dateFilter = EventDateFilter.all;
    _customDate = null;
    notifyListeners();
  }

  Future<EventModel?> createEvent(EventModel event) async {
    _errorMessage = null;
    try {
      final created = await _eventService.createEvent(event);
      _events = [created, ..._events];
      notifyListeners();
      return created;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<EventModel?> updateEvent(EventModel event) async {
    _errorMessage = null;
    try {
      final updated = await _eventService.updateEvent(event);
      _events = _events.map((e) => e.id == updated.id ? updated : e).toList();
      notifyListeners();
      return updated;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteEvent(String id) async {
    _errorMessage = null;
    try {
      await _eventService.deleteEvent(id);
      _events = _events.where((e) => e.id != id).toList();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleAttendance({
    required String eventId,
    required String userId,
  }) async {
    _errorMessage = null;
    try {
      final updated = await _eventService.toggleAttendance(
        eventId: eventId,
        userId: userId,
      );
      _events = _events.map((e) => e.id == updated.id ? updated : e).toList();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }
}
