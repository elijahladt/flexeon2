import 'dart:async';

import 'package:flexeon/models/exercise_model.dart';
import 'package:flexeon/models/session_model.dart';
import 'package:flexeon/models/user_model.dart';
import 'package:flexeon/services/supabase_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appControllerProvider = ChangeNotifierProvider<AppController>((ref) {
  final controller = AppController(ref.watch(supabaseServiceProvider));
  return controller;
});

class AppController extends ChangeNotifier {
  AppController(this._supabaseService) {
    _bootstrap();
  }

  final SupabaseService _supabaseService;
  StreamSubscription<AppUser?>? _authSubscription;

  bool _isInitializing = true;
  bool _isBusy = false;
  String? _errorMessage;
  AppUser? _currentUser;
  UserProfile? _profile;
  List<ExerciseModel> _exercises = const <ExerciseModel>[];
  List<SessionModel> _sessions = const <SessionModel>[];
  List<PainLogEntry> _painLogs = const <PainLogEntry>[];

  bool get isInitializing => _isInitializing;
  bool get isBusy => _isBusy;
  bool get isAuthenticated => _currentUser != null;
  bool get needsOnboarding => isAuthenticated && _profile == null;
  bool get isSupabaseConfigured => _supabaseService.isConfigured;
  String? get errorMessage => _errorMessage;
  AppUser? get currentUser => _currentUser;
  UserProfile? get profile => _profile;
  List<ExerciseModel> get exercises => _exercises;
  List<SessionModel> get sessions => _sessions;
  List<PainLogEntry> get painLogs => _painLogs;

  Future<void> _bootstrap() async {
    try {
      _currentUser = _supabaseService.currentUser;
      _exercises = await _supabaseService.fetchExercises();

      if (_currentUser != null) {
        await _loadUserData(_currentUser!);
      }

      _authSubscription = _supabaseService.authStateChanges().listen((
        user,
      ) async {
        _currentUser = user;

        if (user == null) {
          _profile = null;
          _sessions = const <SessionModel>[];
          _painLogs = const <PainLogEntry>[];
          notifyListeners();
          return;
        }

        await _loadUserData(user);
        notifyListeners();
      });
    } catch (error) {
      _errorMessage = _friendlyError(error);
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> _loadUserData(AppUser user) async {
    _profile = await _supabaseService.fetchProfile(user.id);
    _sessions = await _supabaseService.fetchSessionHistory(user.id);
    _painLogs = await _supabaseService.fetchPainHistory(user.id);
  }

  Future<void> refreshDashboard() async {
    if (_currentUser == null) {
      _exercises = await _supabaseService.fetchExercises();
      notifyListeners();
      return;
    }

    await _runAction(() async {
      _exercises = await _supabaseService.fetchExercises();
      await _loadUserData(_currentUser!);
    });
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _runAction(
      () => _supabaseService.signInWithEmail(email: email, password: password),
    );
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    await _runAction(
      () => _supabaseService.signUpWithEmail(email: email, password: password),
    );
  }

  Future<void> signInWithGoogle() async {
    await _runAction(_supabaseService.signInWithGoogle);
  }

  Future<void> signInWithApple() async {
    await _runAction(_supabaseService.signInWithApple);
  }

  Future<void> continueInDemoMode() async {
    await signInWithEmail(email: 'demo@flexeon.app', password: 'demo-mode');
  }

  Future<void> signOut() async {
    await _runAction(_supabaseService.signOut);
  }

  Future<void> saveOnboarding({
    required String injury,
    required int age,
    required int painBaseline,
    required String injuryDuration,
    required List<String> bodyParts,
  }) async {
    final user = _currentUser;
    if (user == null) {
      return;
    }

    final profile = UserProfile(
      id: _profile?.id ?? 'profile-${DateTime.now().microsecondsSinceEpoch}',
      userId: user.id,
      injury: injury,
      age: age,
      painBaseline: painBaseline,
      bodyParts: bodyParts,
      injuryDuration: injuryDuration,
      createdAt: _profile?.createdAt ?? DateTime.now(),
    );

    await _runAction(() async {
      await _supabaseService.upsertProfile(profile);
      _profile = profile;
      await _loadUserData(user);
    });
  }

  Future<void> logPain({required int painLevel, required String note}) async {
    final user = _currentUser;
    if (user == null) {
      return;
    }

    await _runAction(() async {
      await _supabaseService.logPain(
        user: user,
        painLevel: painLevel,
        note: note,
      );
      _painLogs = await _supabaseService.fetchPainHistory(user.id);
    });
  }

  Future<SessionModel> createSessionDraft(
    ExerciseModel exercise, {
    int reps = 0,
    int durationSeconds = 0,
  }) async {
    final user = _currentUser;
    if (user == null) {
      throw StateError('A user must be signed in to start a session.');
    }

    return _supabaseService.createSessionDraft(
      user: user,
      exercise: exercise,
      reps: reps,
      durationSeconds: durationSeconds,
    );
  }

  Future<SessionModel> completeSession(SessionModel session) async {
    late SessionModel savedSession;

    await _runAction(() async {
      savedSession = await _supabaseService.completeSession(session);
      if (_currentUser != null) {
        _sessions = await _supabaseService.fetchSessionHistory(
          _currentUser!.id,
        );
      }
    });

    return savedSession;
  }

  ExerciseModel? exerciseById(String exerciseId) {
    for (final exercise in _exercises) {
      if (exercise.id == exerciseId) {
        return exercise;
      }
    }
    return null;
  }

  SessionModel? sessionById(String sessionId) {
    for (final session in _sessions) {
      if (session.id == sessionId) {
        return session;
      }
    }
    return null;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _runAction(Future<void> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
    } catch (error) {
      _errorMessage = _friendlyError(error);
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString().trim();
    if (message.startsWith('Exception:')) {
      return message.replaceFirst('Exception:', '').trim();
    }
    return message;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _supabaseService.dispose();
    super.dispose();
  }
}
