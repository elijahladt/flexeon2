class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    this.isDemoUser = false,
  });

  final String id;
  final String email;
  final String displayName;
  final bool isDemoUser;

  String get firstName {
    if (displayName.trim().isNotEmpty) {
      return displayName.trim().split(' ').first;
    }

    if (email.contains('@')) {
      return email.split('@').first;
    }

    return 'Patient';
  }
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.userId,
    required this.injury,
    required this.age,
    required this.painBaseline,
    required this.bodyParts,
    required this.injuryDuration,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String injury;
  final int age;
  final int painBaseline;
  final List<String> bodyParts;
  final String injuryDuration;
  final DateTime createdAt;

  UserProfile copyWith({
    String? id,
    String? userId,
    String? injury,
    int? age,
    int? painBaseline,
    List<String>? bodyParts,
    String? injuryDuration,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      injury: injury ?? this.injury,
      age: age ?? this.age,
      painBaseline: painBaseline ?? this.painBaseline,
      bodyParts: bodyParts ?? this.bodyParts,
      injuryDuration: injuryDuration ?? this.injuryDuration,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'injury': injury,
      'age': age,
      'pain_baseline': painBaseline,
      'body_parts': bodyParts,
      'injury_duration': injuryDuration,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String? ?? '',
      userId: map['user_id'] as String? ?? '',
      injury: map['injury'] as String? ?? '',
      age: map['age'] as int? ?? 0,
      painBaseline: map['pain_baseline'] as int? ?? 0,
      bodyParts: (map['body_parts'] as List<dynamic>? ?? const [])
          .map((part) => '$part')
          .toList(),
      injuryDuration: map['injury_duration'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
