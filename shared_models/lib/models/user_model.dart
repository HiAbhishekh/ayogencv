import 'package:cloud_firestore/cloud_firestore.dart';

/// Base user model shared between vendor and client apps
class UserModel {
  final String id;
  final String email;
  final String? phone;
  final UserType userType;
  final UserProfile profile;
  final UserPreferences preferences;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.email,
    this.phone,
    required this.userType,
    required this.profile,
    required this.preferences,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      email: map['email'] ?? '',
      phone: map['phone'],
      userType: UserType.fromString(map['userType'] ?? 'client'),
      profile: UserProfile.fromMap(map['profile'] ?? {}),
      preferences: UserPreferences.fromMap(map['preferences'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'phone': phone,
      'userType': userType.toString().split('.').last,
      'profile': profile.toMap(),
      'preferences': preferences.toMap(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? phone,
    UserType? userType,
    UserProfile? profile,
    UserPreferences? preferences,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      userType: userType ?? this.userType,
      profile: profile ?? this.profile,
      preferences: preferences ?? this.preferences,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum UserType {
  vendor,
  client;

  static UserType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'vendor':
        return UserType.vendor;
      case 'client':
        return UserType.client;
      default:
        return UserType.client;
    }
  }
}

class UserProfile {
  final String name;
  final String? avatar;
  final bool isVerified;
  final DateTime? verifiedAt;

  const UserProfile({
    required this.name,
    this.avatar,
    this.isVerified = false,
    this.verifiedAt,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] ?? '',
      avatar: map['avatar'],
      isVerified: map['isVerified'] ?? false,
      verifiedAt: map['verifiedAt'] != null
          ? (map['verifiedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'avatar': avatar,
      'isVerified': isVerified,
      'verifiedAt': verifiedAt != null ? Timestamp.fromDate(verifiedAt!) : null,
    };
  }

  UserProfile copyWith({
    String? name,
    String? avatar,
    bool? isVerified,
    DateTime? verifiedAt,
  }) {
    return UserProfile(
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      isVerified: isVerified ?? this.isVerified,
      verifiedAt: verifiedAt ?? this.verifiedAt,
    );
  }
}

class UserPreferences {
  final bool notifications;
  final String language;
  final String theme;

  const UserPreferences({
    this.notifications = true,
    this.language = 'en',
    this.theme = 'light',
  });

  factory UserPreferences.fromMap(Map<String, dynamic> map) {
    return UserPreferences(
      notifications: map['notifications'] ?? true,
      language: map['language'] ?? 'en',
      theme: map['theme'] ?? 'light',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'notifications': notifications,
      'language': language,
      'theme': theme,
    };
  }

  UserPreferences copyWith({
    bool? notifications,
    String? language,
    String? theme,
  }) {
    return UserPreferences(
      notifications: notifications ?? this.notifications,
      language: language ?? this.language,
      theme: theme ?? this.theme,
    );
  }
}
