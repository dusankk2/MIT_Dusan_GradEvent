/// Uloge korisnika u aplikaciji GradEvent.
enum UserRole {
  guest,
  user,
  admin;

  static UserRole fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'user':
      case 'registered':
        return UserRole.user;
      default:
        return UserRole.guest;
    }
  }

  String get apiValue {
    switch (this) {
      case UserRole.admin:
        return 'admin';
      case UserRole.user:
        return 'user';
      case UserRole.guest:
        return 'guest';
    }
  }

  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.user:
        return 'Korisnik';
      case UserRole.guest:
        return 'Gost';
    }
  }
}

/// Model korisnika (kompatibilan sa MongoDB User kolekcijom).
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.city = 'Novi Sad',
    this.bio = '',
    this.avatarUrl,
    this.isBlocked = false,
    this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String city;
  final String bio;
  final String? avatarUrl;
  final bool isBlocked;
  final DateTime? createdAt;

  /// Inicijali za prikaz u avataru kada korisnik nema sliku.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'G';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: UserRole.fromString(json['role']?.toString()),
      city: (json['city'] ?? 'Novi Sad').toString(),
      bio: (json['bio'] ?? '').toString(),
      avatarUrl: json['avatarUrl']?.toString(),
      isBlocked: json['isBlocked'] == true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.apiValue,
      'city': city,
      'bio': bio,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      'isBlocked': isBlocked,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? city,
    String? bio,
    String? avatarUrl,
    bool? isBlocked,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      city: city ?? this.city,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isBlocked: isBlocked ?? this.isBlocked,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
