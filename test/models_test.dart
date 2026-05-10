import 'package:flexeon/models/exercise_model.dart';
import 'package:flexeon/models/session_model.dart';
import 'package:flexeon/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('user profile serializes expected onboarding fields', () {
    final profile = UserProfile(
      id: 'profile-1',
      userId: 'user-1',
      injury: 'Shoulder impingement',
      age: 29,
      painBaseline: 3,
      bodyParts: const ['left-shoulder', 'upper-back'],
      injuryDuration: '1-4 weeks',
      createdAt: DateTime.parse('2026-05-09T12:00:00.000Z'),
    );

    final parsed = UserProfile.fromMap(profile.toMap());

    expect(parsed.injury, profile.injury);
    expect(parsed.bodyParts, profile.bodyParts);
    expect(parsed.painBaseline, 3);
  });

  test('exercise metadata backfills pose defaults from exercise name', () {
    final exercise = ExerciseModel.fromMap({
      'id': 'heel-slides',
      'name': 'Heel Slides',
      'body_part': 'Knee',
      'difficulty': 'Beginner',
    });

    expect(exercise.targetAngle, 70);
    expect(exercise.primaryTriplet, ['leftHip', 'leftKnee', 'leftAnkle']);
  });

  test('session map preserves analytics fields', () {
    final session = SessionModel(
      id: 'session-1',
      userId: 'user-1',
      exerciseId: 'shoulder-flexion',
      exerciseName: 'Shoulder Flexion',
      formScore: 88,
      reps: 12,
      durationSeconds: 95,
      feedbackSummary: 'Smooth tempo and good shoulder control.',
      createdAt: DateTime.parse('2026-05-09T12:00:00.000Z'),
    );

    final parsed = SessionModel.fromMap(session.toInsertMap());

    expect(parsed.reps, 12);
    expect(parsed.durationSeconds, 95);
    expect(parsed.feedbackSummary, contains('Smooth tempo'));
  });
}
