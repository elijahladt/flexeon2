class SessionModel {
  const SessionModel({
    required this.id,
    required this.userId,
    required this.exerciseId,
    required this.exerciseName,
    required this.formScore,
    required this.reps,
    required this.durationSeconds,
    required this.feedbackSummary,
    required this.createdAt,
    this.isDraft = false,
  });

  final String id;
  final String userId;
  final String exerciseId;
  final String exerciseName;
  final double formScore;
  final int reps;
  final int durationSeconds;
  final String feedbackSummary;
  final DateTime createdAt;
  final bool isDraft;

  SessionModel copyWith({
    String? id,
    String? userId,
    String? exerciseId,
    String? exerciseName,
    double? formScore,
    int? reps,
    int? durationSeconds,
    String? feedbackSummary,
    DateTime? createdAt,
    bool? isDraft,
  }) {
    return SessionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      formScore: formScore ?? this.formScore,
      reps: reps ?? this.reps,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      feedbackSummary: feedbackSummary ?? this.feedbackSummary,
      createdAt: createdAt ?? this.createdAt,
      isDraft: isDraft ?? this.isDraft,
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'id': id,
      'user_id': userId,
      'exercise_id': exerciseId,
      'exercise_name': exerciseName,
      'form_score': formScore.round(),
      'reps': reps,
      'duration_seconds': durationSeconds,
      'feedback_summary': feedbackSummary,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SessionModel.fromMap(Map<String, dynamic> map) {
    return SessionModel(
      id: map['id'] as String? ?? '',
      userId: map['user_id'] as String? ?? '',
      exerciseId: map['exercise_id'] as String? ?? '',
      exerciseName: map['exercise_name'] as String? ?? 'Exercise Session',
      formScore: (map['form_score'] as num?)?.toDouble() ?? 0,
      reps: map['reps'] as int? ?? 0,
      durationSeconds: map['duration_seconds'] as int? ?? 0,
      feedbackSummary: map['feedback_summary'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class PainLogEntry {
  const PainLogEntry({
    required this.id,
    required this.userId,
    required this.painLevel,
    required this.date,
    required this.note,
  });

  final String id;
  final String userId;
  final int painLevel;
  final DateTime date;
  final String note;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'pain_level': painLevel,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  factory PainLogEntry.fromMap(Map<String, dynamic> map) {
    return PainLogEntry(
      id: map['id'] as String? ?? '',
      userId: map['user_id'] as String? ?? '',
      painLevel: map['pain_level'] as int? ?? 0,
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      note: map['note'] as String? ?? '',
    );
  }
}
