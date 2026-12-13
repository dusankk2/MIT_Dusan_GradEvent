/// Status dogadjaja za moderaciju i prikaz.
enum EventStatus {
  active,
  featured,
  cancelled;

  static EventStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'featured':
        return EventStatus.featured;
      case 'cancelled':
        return EventStatus.cancelled;
      default:
        return EventStatus.active;
    }
  }

  String get apiValue => name;
}

/// Model lokalnog dogadjaja (kompatibilan sa MongoDB Event kolekcijom).
class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.categoryName,
    required this.dateTime,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.organizerId,
    required this.organizerName,
    this.imageUrl,
    this.attendeeIds = const [],
    this.maxAttendees,
    this.status = EventStatus.active,
    this.isOutdoor = true,
    this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String categoryId;
  final String categoryName;
  final DateTime dateTime;
  final String address;
  final String city;
  final double latitude;
  final double longitude;
  final String organizerId;
  final String organizerName;
  final String? imageUrl;
  final List<String> attendeeIds;
  final int? maxAttendees;
  final EventStatus status;
  final bool isOutdoor;
  final DateTime? createdAt;

  int get attendeesCount => attendeeIds.length;

  bool isUserAttending(String? userId) {
    if (userId == null || userId.isEmpty) return false;
    return attendeeIds.contains(userId);
  }

  bool get isPast => dateTime.isBefore(DateTime.now());

  factory EventModel.fromJson(Map<String, dynamic> json) {
    // Podrska i za string ID i za populisan Mongoose objekat.
    final rawCategory = json['category'] ?? json['categoryId'];
    String catId = '';
    String catName = (json['categoryName'] ?? 'Ostalo').toString();
    if (rawCategory is Map<String, dynamic>) {
      catId = (rawCategory['_id'] ?? rawCategory['id'] ?? '').toString();
      catName = (rawCategory['name'] ?? catName).toString();
    } else if (rawCategory != null) {
      catId = rawCategory.toString();
    }

    final rawOrganizer = json['organizer'] ?? json['organizerId'];
    String orgId = '';
    String orgName = (json['organizerName'] ?? 'Organizator').toString();
    if (rawOrganizer is Map<String, dynamic>) {
      orgId = (rawOrganizer['_id'] ?? rawOrganizer['id'] ?? '').toString();
      orgName = (rawOrganizer['name'] ?? orgName).toString();
    } else if (rawOrganizer != null) {
      orgId = rawOrganizer.toString();
    }

    final rawAttendees = json['attendees'] ?? json['attendeeIds'];
    final List<String> parsedAttendees = [];
    if (rawAttendees is List) {
      for (final item in rawAttendees) {
        if (item is Map<String, dynamic>) {
          parsedAttendees.add((item['_id'] ?? item['id'] ?? '').toString());
        } else {
          parsedAttendees.add(item.toString());
        }
      }
    }

    return EventModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      categoryId: catId,
      categoryName: catName,
      dateTime: DateTime.tryParse((json['dateTime'] ?? '').toString()) ??
          DateTime.now(),
      address: (json['address'] ?? '').toString(),
      city: (json['city'] ?? 'Novi Sad').toString(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 45.2671,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 19.8335,
      organizerId: orgId,
      organizerName: orgName,
      imageUrl: json['imageUrl']?.toString(),
      attendeeIds: parsedAttendees,
      maxAttendees: (json['maxAttendees'] as num?)?.toInt(),
      status: EventStatus.fromString(json['status']?.toString()),
      isOutdoor: json['isOutdoor'] ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'dateTime': dateTime.toIso8601String(),
      'address': address,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
      'organizerId': organizerId,
      'organizerName': organizerName,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'attendeeIds': attendeeIds,
      if (maxAttendees != null) 'maxAttendees': maxAttendees,
      'status': status.apiValue,
      'isOutdoor': isOutdoor,
    };
  }

  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    String? categoryId,
    String? categoryName,
    DateTime? dateTime,
    String? address,
    String? city,
    double? latitude,
    double? longitude,
    String? organizerId,
    String? organizerName,
    String? imageUrl,
    List<String>? attendeeIds,
    int? maxAttendees,
    EventStatus? status,
    bool? isOutdoor,
    DateTime? createdAt,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      dateTime: dateTime ?? this.dateTime,
      address: address ?? this.address,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      organizerId: organizerId ?? this.organizerId,
      organizerName: organizerName ?? this.organizerName,
      imageUrl: imageUrl ?? this.imageUrl,
      attendeeIds: attendeeIds ?? this.attendeeIds,
      maxAttendees: maxAttendees ?? this.maxAttendees,
      status: status ?? this.status,
      isOutdoor: isOutdoor ?? this.isOutdoor,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
