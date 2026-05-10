class ExerciseModel {
  const ExerciseModel({
    required this.id,
    required this.name,
    required this.bodyPart,
    required this.difficulty,
    required this.overview,
    required this.targetAngle,
    required this.recommendedReps,
    required this.recommendedSeconds,
    required this.primaryTriplet,
    this.alternateTriplet = const [],
  });

  final String id;
  final String name;
  final String bodyPart;
  final String difficulty;
  final String overview;
  final double targetAngle;
  final int recommendedReps;
  final int recommendedSeconds;
  final List<String> primaryTriplet;
  final List<String> alternateTriplet;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'body_part': bodyPart,
      'difficulty': difficulty,
    };
  }

  ExerciseModel copyWith({
    String? id,
    String? name,
    String? bodyPart,
    String? difficulty,
    String? overview,
    double? targetAngle,
    int? recommendedReps,
    int? recommendedSeconds,
    List<String>? primaryTriplet,
    List<String>? alternateTriplet,
  }) {
    return ExerciseModel(
      id: id ?? this.id,
      name: name ?? this.name,
      bodyPart: bodyPart ?? this.bodyPart,
      difficulty: difficulty ?? this.difficulty,
      overview: overview ?? this.overview,
      targetAngle: targetAngle ?? this.targetAngle,
      recommendedReps: recommendedReps ?? this.recommendedReps,
      recommendedSeconds: recommendedSeconds ?? this.recommendedSeconds,
      primaryTriplet: primaryTriplet ?? this.primaryTriplet,
      alternateTriplet: alternateTriplet ?? this.alternateTriplet,
    );
  }

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    final name = map['name'] as String? ?? 'Mobility Drill';
    final metadata = _metadataForName(name);

    return ExerciseModel(
      id: map['id'] as String? ?? name.toLowerCase().replaceAll(' ', '-'),
      name: name,
      bodyPart: map['body_part'] as String? ?? metadata.bodyPart,
      difficulty: map['difficulty'] as String? ?? metadata.difficulty,
      overview: map['overview'] as String? ?? metadata.overview,
      targetAngle:
          (map['target_angle'] as num?)?.toDouble() ?? metadata.targetAngle,
      recommendedReps:
          map['recommended_reps'] as int? ?? metadata.recommendedReps,
      recommendedSeconds:
          map['recommended_seconds'] as int? ?? metadata.recommendedSeconds,
      primaryTriplet:
          (map['primary_triplet'] as List<dynamic>?)
              ?.map((entry) => '$entry')
              .toList() ??
          metadata.primaryTriplet,
      alternateTriplet:
          (map['alternate_triplet'] as List<dynamic>?)
              ?.map((entry) => '$entry')
              .toList() ??
          metadata.alternateTriplet,
    );
  }

  static ExerciseMetadata _metadataForName(String name) {
    final normalized = name.toLowerCase();
    if (normalized.contains('abduction')) {
      return const ExerciseMetadata(
        bodyPart: 'Shoulder',
        difficulty: 'Moderate',
        overview: 'Lift your arm out to the side with slow, controlled motion.',
        targetAngle: 90,
        recommendedReps: 10,
        recommendedSeconds: 90,
        primaryTriplet: ['leftElbow', 'leftShoulder', 'leftHip'],
        alternateTriplet: ['rightElbow', 'rightShoulder', 'rightHip'],
      );
    }
    if (normalized.contains('heel')) {
      return const ExerciseMetadata(
        bodyPart: 'Knee',
        difficulty: 'Beginner',
        overview: 'Slide the heel toward your hip to gently improve knee bend.',
        targetAngle: 70,
        recommendedReps: 12,
        recommendedSeconds: 75,
        primaryTriplet: ['leftHip', 'leftKnee', 'leftAnkle'],
        alternateTriplet: ['rightHip', 'rightKnee', 'rightAnkle'],
      );
    }
    if (normalized.contains('straight')) {
      return const ExerciseMetadata(
        bodyPart: 'Hip',
        difficulty: 'Moderate',
        overview: 'Lift the straight leg while keeping your core steady.',
        targetAngle: 155,
        recommendedReps: 10,
        recommendedSeconds: 90,
        primaryTriplet: ['leftShoulder', 'leftHip', 'leftKnee'],
        alternateTriplet: ['rightShoulder', 'rightHip', 'rightKnee'],
      );
    }
    return const ExerciseMetadata(
      bodyPart: 'Shoulder',
      difficulty: 'Beginner',
      overview: 'Raise your arm forward with smooth pacing and steady posture.',
      targetAngle: 90,
      recommendedReps: 10,
      recommendedSeconds: 90,
      primaryTriplet: ['leftElbow', 'leftShoulder', 'leftHip'],
      alternateTriplet: ['rightElbow', 'rightShoulder', 'rightHip'],
    );
  }
}

class ExerciseMetadata {
  const ExerciseMetadata({
    required this.bodyPart,
    required this.difficulty,
    required this.overview,
    required this.targetAngle,
    required this.recommendedReps,
    required this.recommendedSeconds,
    required this.primaryTriplet,
    required this.alternateTriplet,
  });

  final String bodyPart;
  final String difficulty;
  final String overview;
  final double targetAngle;
  final int recommendedReps;
  final int recommendedSeconds;
  final List<String> primaryTriplet;
  final List<String> alternateTriplet;
}
