import 'dart:async';

import 'package:flexeon/models/exercise_model.dart';
import 'package:flexeon/models/session_model.dart';
import 'package:flexeon/models/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabaseServiceProvider = Provider<SupabaseService>(
  (ref) => throw UnimplementedError('SupabaseService must be overridden.'),
);

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
const _redirectUrl = 'flexeon://login-callback/';

class SupabaseService {
  SupabaseService();

  final StreamController<AppUser?> _mockAuthController =
      StreamController<AppUser?>.broadcast();

  bool _initialized = false;
  AppUser? _mockUser;
  UserProfile? _mockProfile;
  final List<SessionModel> _mockSessions = <SessionModel>[];
  final List<PainLogEntry> _mockPainLogs = <PainLogEntry>[
    PainLogEntry(
      id: 'pain-1',
      userId: 'demo-user',
      painLevel: 4,
      date: DateTime.now().subtract(const Duration(days: 4)),
      note: 'Morning stiffness before mobility work.',
    ),
    PainLogEntry(
      id: 'pain-2',
      userId: 'demo-user',
      painLevel: 3,
      date: DateTime.now().subtract(const Duration(days: 2)),
      note: 'Improved after consistent stretching.',
    ),
  ];

  bool get isConfigured =>
      _supabaseUrl.isNotEmpty &&
      _supabaseAnonKey.isNotEmpty &&
      _supabaseUrl.startsWith('http');

  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    if (isConfigured) {
      await Supabase.initialize(
        url: _supabaseUrl,
        anonKey: _supabaseAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
    }

    _initialized = true;
  }

  AppUser? get currentUser {
    if (!isConfigured) {
      return _mockUser;
    }

    final user = Supabase.instance.client.auth.currentUser;
    return user == null ? null : _mapSupabaseUser(user);
  }

  Stream<AppUser?> authStateChanges() {
    if (!isConfigured) {
      return _mockAuthController.stream;
    }

    return Supabase.instance.client.auth.onAuthStateChange.map(
      (state) => state.session?.user == null
          ? null
          : _mapSupabaseUser(state.session!.user),
    );
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!isConfigured) {
      _mockUser = AppUser(
        id: 'demo-user',
        email: email.isEmpty ? 'demo@flexeon.app' : email,
        displayName: 'Demo Patient',
        isDemoUser: true,
      );
      _mockAuthController.add(_mockUser);
      return;
    }

    await Supabase.instance.client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    if (!isConfigured) {
      _mockUser = AppUser(
        id: 'demo-user',
        email: email.isEmpty ? 'demo@flexeon.app' : email,
        displayName: 'Demo Patient',
        isDemoUser: true,
      );
      _mockAuthController.add(_mockUser);
      return;
    }

    await Supabase.instance.client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<void> signInWithGoogle() async {
    if (!isConfigured) {
      _mockUser = const AppUser(
        id: 'demo-user',
        email: 'google-demo@flexeon.app',
        displayName: 'Google Demo',
        isDemoUser: true,
      );
      _mockAuthController.add(_mockUser);
      return;
    }

    await Supabase.instance.client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: _redirectUrl,
    );
  }

  Future<void> signInWithApple() async {
    if (!isConfigured) {
      _mockUser = const AppUser(
        id: 'demo-user',
        email: 'apple-demo@flexeon.app',
        displayName: 'Apple Demo',
        isDemoUser: true,
      );
      _mockAuthController.add(_mockUser);
      return;
    }

    await Supabase.instance.client.auth.signInWithOAuth(
      OAuthProvider.apple,
      redirectTo: _redirectUrl,
    );
  }

  Future<void> signOut() async {
    if (!isConfigured) {
      _mockUser = null;
      _mockProfile = null;
      _mockAuthController.add(null);
      return;
    }

    await Supabase.instance.client.auth.signOut();
  }

  Future<UserProfile?> fetchProfile(String userId) async {
    if (!isConfigured) {
      return _mockProfile;
    }

    final response = await Supabase.instance.client
        .from('profiles')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return UserProfile.fromMap(Map<String, dynamic>.from(response));
  }

  Future<void> upsertProfile(UserProfile profile) async {
    if (!isConfigured) {
      _mockProfile = profile;
      return;
    }

    await Supabase.instance.client
        .from('profiles')
        .upsert(profile.toMap(), onConflict: 'user_id');
  }

  Future<List<ExerciseModel>> fetchExercises() async {
    if (!isConfigured) {
      return List<ExerciseModel>.from(_mockExercises);
    }

    final response = await Supabase.instance.client
        .from('exercises')
        .select()
        .order('name');
    final rows = List<Map<String, dynamic>>.from(response as List);

    if (rows.isEmpty) {
      return List<ExerciseModel>.from(_mockExercises);
    }

    return rows.map(ExerciseModel.fromMap).toList();
  }

  Future<SessionModel> createSessionDraft({
    required AppUser user,
    required ExerciseModel exercise,
    int reps = 0,
    int durationSeconds = 0,
  }) async {
    return SessionModel(
      id: 'draft-${DateTime.now().microsecondsSinceEpoch}',
      userId: user.id,
      exerciseId: exercise.id,
      exerciseName: exercise.name,
      formScore: 0,
      reps: reps,
      durationSeconds: durationSeconds,
      feedbackSummary: '',
      createdAt: DateTime.now(),
      isDraft: true,
    );
  }

  Future<SessionModel> completeSession(SessionModel session) async {
    final completedSession = session.copyWith(isDraft: false);

    if (!isConfigured) {
      _mockSessions.removeWhere(
        (existing) => existing.id == completedSession.id,
      );
      _mockSessions.add(completedSession);
      return completedSession;
    }

    final response = await Supabase.instance.client
        .from('sessions')
        .insert(completedSession.toInsertMap())
        .select()
        .single();

    return SessionModel.fromMap(Map<String, dynamic>.from(response));
  }

  Future<void> logPain({
    required AppUser user,
    required int painLevel,
    required String note,
  }) async {
    final entry = PainLogEntry(
      id: 'pain-${DateTime.now().microsecondsSinceEpoch}',
      userId: user.id,
      painLevel: painLevel,
      date: DateTime.now(),
      note: note,
    );

    if (!isConfigured) {
      _mockPainLogs.add(entry);
      return;
    }

    await Supabase.instance.client.from('pain_logs').insert(entry.toMap());
  }

  Future<List<PainLogEntry>> fetchPainHistory(String userId) async {
    if (!isConfigured) {
      return _mockPainLogs.where((entry) => entry.userId == userId).toList()
        ..sort((a, b) => a.date.compareTo(b.date));
    }

    final response = await Supabase.instance.client
        .from('pain_logs')
        .select()
        .eq('user_id', userId)
        .order('date');
    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows.map(PainLogEntry.fromMap).toList();
  }

  Future<List<SessionModel>> fetchSessionHistory(String userId) async {
    if (!isConfigured) {
      return _mockSessions.where((session) => session.userId == userId).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }

    final response = await Supabase.instance.client
        .from('sessions')
        .select()
        .eq('user_id', userId)
        .order('created_at');
    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows.map(SessionModel.fromMap).toList();
  }

  void dispose() {
    _mockAuthController.close();
  }

  AppUser _mapSupabaseUser(User user) {
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    final displayName =
        metadata['full_name'] as String? ??
        metadata['name'] as String? ??
        user.email?.split('@').first ??
        'Patient';

    return AppUser(
      id: user.id,
      email: user.email ?? '',
      displayName: displayName,
    );
  }

  List<ExerciseModel> get _mockExercises => const <ExerciseModel>[
    ExerciseModel(
      id: 'shoulder-flexion',
      name: 'Shoulder Flexion',
      bodyPart: 'Shoulder',
      difficulty: 'Beginner',
      overview:
          'Raise your arm forward and overhead within a comfortable range.',
      targetAngle: 90,
      recommendedReps: 10,
      recommendedSeconds: 90,
      primaryTriplet: ['leftElbow', 'leftShoulder', 'leftHip'],
      alternateTriplet: ['rightElbow', 'rightShoulder', 'rightHip'],
    ),
    ExerciseModel(
      id: 'shoulder-abduction',
      name: 'Shoulder Abduction',
      bodyPart: 'Shoulder',
      difficulty: 'Moderate',
      overview:
          'Lift your arm out to the side while keeping the shoulder relaxed.',
      targetAngle: 90,
      recommendedReps: 10,
      recommendedSeconds: 90,
      primaryTriplet: ['leftElbow', 'leftShoulder', 'leftHip'],
      alternateTriplet: ['rightElbow', 'rightShoulder', 'rightHip'],
    ),
    ExerciseModel(
      id: 'heel-slides',
      name: 'Heel Slides',
      bodyPart: 'Knee',
      difficulty: 'Beginner',
      overview:
          'Slide the heel toward your hips to rebuild smooth knee mobility.',
      targetAngle: 70,
      recommendedReps: 12,
      recommendedSeconds: 75,
      primaryTriplet: ['leftHip', 'leftKnee', 'leftAnkle'],
      alternateTriplet: ['rightHip', 'rightKnee', 'rightAnkle'],
    ),
    ExerciseModel(
      id: 'straight-leg-raises',
      name: 'Straight Leg Raises',
      bodyPart: 'Hip',
      difficulty: 'Moderate',
      overview:
          'Lift the straight leg with a braced core and controlled lowering.',
      targetAngle: 155,
      recommendedReps: 10,
      recommendedSeconds: 90,
      primaryTriplet: ['leftShoulder', 'leftHip', 'leftKnee'],
      alternateTriplet: ['rightShoulder', 'rightHip', 'rightKnee'],
    ),
  ];
}
