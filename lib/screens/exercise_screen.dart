import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flexeon/models/exercise_model.dart';
import 'package:flexeon/models/session_model.dart';
import 'package:flexeon/providers/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:permission_handler/permission_handler.dart';

class ExerciseScreen extends ConsumerStatefulWidget {
  const ExerciseScreen({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  ConsumerState<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends ConsumerState<ExerciseScreen> {
  final PoseDetector _poseDetector = PoseDetector(
    options: PoseDetectorOptions(
      mode: PoseDetectionMode.single,
      model: PoseDetectionModel.accurate,
    ),
  );

  CameraController? _cameraController;
  Timer? _sessionTicker;
  Timer? _analysisTicker;
  ExerciseModel? _exercise;
  Pose? _latestPose;
  Size _capturedImageSize = Size.zero;
  bool _cameraReady = false;
  bool _cameraDenied = false;
  bool _sessionActive = false;
  bool _isProcessing = false;
  bool _repInRange = false;
  String _coachMessage = 'Frame yourself comfortably and press start.';
  int _elapsedSeconds = 0;
  int _repCount = 0;
  double _formScore = 0;
  int _formSamples = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _exercise = ref
          .read(appControllerProvider)
          .exerciseById(widget.exerciseId);
      _initializeCamera();
    });
  }

  @override
  void dispose() {
    _sessionTicker?.cancel();
    _analysisTicker?.cancel();
    _cameraController?.dispose();
    _poseDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final exercise =
        _exercise ??
        ref.watch(appControllerProvider).exerciseById(widget.exerciseId);

    if (exercise == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Exercise')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'This exercise could not be found. Return to the dashboard and choose another routine.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
      );
    }

    _exercise = exercise;

    return Scaffold(
      appBar: AppBar(title: Text(exercise.name)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exercise.overview, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _SessionMetric(
                          label: 'Target',
                          value: '${exercise.recommendedReps} reps',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SessionMetric(
                          label: 'Timer',
                          value: '${_elapsedSeconds}s',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SessionMetric(
                          label: 'Form',
                          value: '${_displayScore.round()}%',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _buildCameraCard(context, exercise),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Live coaching', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 10),
                  Text(_coachMessage, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _ActionBadge(
                        icon: Icons.repeat_rounded,
                        label: 'Reps: $_repCount',
                      ),
                      _ActionBadge(
                        icon: Icons.av_timer_rounded,
                        label: 'Duration: ${_elapsedSeconds}s',
                      ),
                      _ActionBadge(
                        icon: Icons.gesture_rounded,
                        label:
                            'Target angle: ${exercise.targetAngle.round()} deg',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _cameraReady && !_sessionActive
                              ? _startSession
                              : null,
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Start session'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _sessionActive ? _finishSession : null,
                          icon: const Icon(Icons.stop_circle_outlined),
                          label: const Text('Finish set'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraCard(BuildContext context, ExerciseModel exercise) {
    final theme = Theme.of(context);

    if (_cameraDenied) {
      return _CameraMessage(
        icon: Icons.no_photography_outlined,
        title: 'Camera permission is required',
        description:
            'Allow camera access so Flexeon can run the pose overlay and form coaching loop.',
      );
    }

    if (!_cameraReady || _cameraController == null) {
      return const _CameraMessage(
        icon: Icons.videocam_outlined,
        title: 'Preparing camera',
        description: 'Loading preview and pose detector resources.',
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        height: 420,
        color: const Color(0xFF03131A),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CameraPreview(_cameraController!),
            CustomPaint(
              painter: _PoseOverlayPainter(
                pose: _latestPose,
                imageSize: _capturedImageSize,
                accent: theme.colorScheme.secondary,
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      _sessionActive
                          ? Icons.fiber_manual_record
                          : Icons.camera_alt_outlined,
                      color: _sessionActive
                          ? theme.colorScheme.secondary
                          : Colors.white,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _sessionActive
                            ? 'Session running. A pose snapshot is being analyzed every few seconds.'
                            : 'Preview ready. Start the session to begin pose snapshots.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _initializeCamera() async {
    final permission = await Permission.camera.request();
    if (!permission.isGranted) {
      if (mounted) {
        setState(() => _cameraDenied = true);
      }
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _coachMessage = 'No camera was found on this device.';
          });
        }
        return;
      }

      final selectedCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        selectedCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _cameraController = controller;
        _cameraReady = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _coachMessage =
              'Camera initialization failed. Check Android camera setup and permissions.';
        });
      }
    }
  }

  void _startSession() {
    if (_cameraController == null || _exercise == null) {
      return;
    }

    setState(() {
      _sessionActive = true;
      _elapsedSeconds = 0;
      _repCount = 0;
      _formScore = 0;
      _formSamples = 0;
      _repInRange = false;
      _coachMessage =
          'Session live. Hold steady while Flexeon samples your form.';
    });

    _sessionTicker?.cancel();
    _analysisTicker?.cancel();

    _sessionTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      setState(() => _elapsedSeconds += 1);
    });

    _analysisTicker = Timer.periodic(const Duration(seconds: 2), (_) {
      _analyzePose();
    });

    _analyzePose();
  }

  Future<void> _finishSession() async {
    final exercise = _exercise;
    if (exercise == null) {
      return;
    }

    _sessionTicker?.cancel();
    _analysisTicker?.cancel();

    setState(() {
      _sessionActive = false;
      _coachMessage =
          'Set completed. Review the summary and save your results.';
    });

    final draft = await ref
        .read(appControllerProvider)
        .createSessionDraft(
          exercise,
          reps: _repCount,
          durationSeconds: _elapsedSeconds,
        );

    if (!mounted) {
      return;
    }

    final completedDraft = draft.copyWith(
      formScore: _displayScore,
      reps: _repCount,
      durationSeconds: _elapsedSeconds,
      feedbackSummary: _coachMessage,
    );

    context.go('/feedback/${completedDraft.id}', extra: completedDraft);
  }

  Future<void> _analyzePose() async {
    final controller = _cameraController;
    final exercise = _exercise;

    if (!_sessionActive ||
        _isProcessing ||
        controller == null ||
        !controller.value.isInitialized ||
        exercise == null) {
      return;
    }

    _isProcessing = true;

    try {
      final image = await controller.takePicture();
      final bytes = await image.readAsBytes();
      final decoded = await decodeImageFromList(bytes);
      final poses = await _poseDetector.processImage(
        InputImage.fromFilePath(image.path),
      );

      final pose = poses.isEmpty ? null : poses.first;
      final angle = pose == null ? null : _poseAngleForExercise(pose, exercise);

      if (!mounted) {
        return;
      }

      setState(() {
        _latestPose = pose;
        _capturedImageSize = Size(
          decoded.width.toDouble(),
          decoded.height.toDouble(),
        );
        _applyPoseFeedback(angle, exercise);
      });

      final file = File(image.path);
      if (file.existsSync()) {
        file.deleteSync();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _coachMessage =
              'Pose analysis missed this sample. Adjust framing and continue.';
        });
      }
    } finally {
      _isProcessing = false;
    }
  }

  void _applyPoseFeedback(double? angle, ExerciseModel exercise) {
    if (angle == null) {
      _repInRange = false;
      _coachMessage = 'Step fully into frame so your joints stay visible.';
      return;
    }

    final tolerance = exercise.bodyPart == 'Shoulder' ? 12.0 : 15.0;
    final delta = (angle - exercise.targetAngle).abs();
    final score = (100 - ((delta / math.max(exercise.targetAngle, 1)) * 100))
        .clamp(0, 100)
        .toDouble();

    _formSamples += 1;
    _formScore = ((_formScore * (_formSamples - 1)) + score) / _formSamples;

    final inRange = delta <= tolerance;
    if (inRange && !_repInRange) {
      _repCount += 1;
    }
    _repInRange = inRange;

    if (inRange) {
      _coachMessage = 'Good form. Hold steady and keep the movement smooth.';
    } else if (angle > exercise.targetAngle + tolerance) {
      _coachMessage =
          'Angle is overshooting the target. Slow the range slightly.';
    } else {
      _coachMessage = 'Angle is short of target. Ease further into the motion.';
    }
  }

  double? _poseAngleForExercise(Pose pose, ExerciseModel exercise) {
    final primary = _landmarksForTriplet(pose, exercise.primaryTriplet);
    if (primary != null) {
      return _angle(primary.$1, primary.$2, primary.$3);
    }

    final alternate = _landmarksForTriplet(pose, exercise.alternateTriplet);
    if (alternate != null) {
      return _angle(alternate.$1, alternate.$2, alternate.$3);
    }

    return null;
  }

  (PoseLandmark, PoseLandmark, PoseLandmark)? _landmarksForTriplet(
    Pose pose,
    List<String> keys,
  ) {
    if (keys.length != 3) {
      return null;
    }

    final a = pose.landmarks[_landmarkType(keys[0])];
    final b = pose.landmarks[_landmarkType(keys[1])];
    final c = pose.landmarks[_landmarkType(keys[2])];

    if (a == null || b == null || c == null) {
      return null;
    }

    return (a, b, c);
  }

  PoseLandmarkType _landmarkType(String value) {
    switch (value) {
      case 'leftElbow':
        return PoseLandmarkType.leftElbow;
      case 'leftShoulder':
        return PoseLandmarkType.leftShoulder;
      case 'leftHip':
        return PoseLandmarkType.leftHip;
      case 'rightElbow':
        return PoseLandmarkType.rightElbow;
      case 'rightShoulder':
        return PoseLandmarkType.rightShoulder;
      case 'rightHip':
        return PoseLandmarkType.rightHip;
      case 'leftKnee':
        return PoseLandmarkType.leftKnee;
      case 'rightKnee':
        return PoseLandmarkType.rightKnee;
      case 'leftAnkle':
        return PoseLandmarkType.leftAnkle;
      case 'rightAnkle':
        return PoseLandmarkType.rightAnkle;
      default:
        return PoseLandmarkType.nose;
    }
  }

  double _angle(PoseLandmark first, PoseLandmark pivot, PoseLandmark third) {
    final firstVector = Offset(first.x - pivot.x, first.y - pivot.y);
    final thirdVector = Offset(third.x - pivot.x, third.y - pivot.y);
    final dot =
        firstVector.dx * thirdVector.dx + firstVector.dy * thirdVector.dy;
    final firstMagnitude = math.sqrt(
      firstVector.dx * firstVector.dx + firstVector.dy * firstVector.dy,
    );
    final thirdMagnitude = math.sqrt(
      thirdVector.dx * thirdVector.dx + thirdVector.dy * thirdVector.dy,
    );

    if (firstMagnitude == 0 || thirdMagnitude == 0) {
      return 0;
    }

    final cosine = (dot / (firstMagnitude * thirdMagnitude)).clamp(-1.0, 1.0);
    return math.acos(cosine) * (180 / math.pi);
  }

  double get _displayScore => _formSamples == 0 ? 0 : _formScore;
}

class _SessionMetric extends StatelessWidget {
  const _SessionMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.45,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _ActionBadge extends StatelessWidget {
  const _ActionBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _CameraMessage extends StatelessWidget {
  const _CameraMessage({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 360,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF03131A),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 42),
            const SizedBox(height: 18),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.82),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _PoseOverlayPainter extends CustomPainter {
  const _PoseOverlayPainter({
    required this.pose,
    required this.imageSize,
    required this.accent,
  });

  final Pose? pose;
  final Size imageSize;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final pose = this.pose;
    if (pose == null || imageSize == Size.zero) {
      return;
    }

    final pointPaint = Paint()..color = accent;
    final linePaint = Paint()
      ..color = accent.withValues(alpha: 0.7)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final points = <PoseLandmarkType>[
      PoseLandmarkType.leftShoulder,
      PoseLandmarkType.rightShoulder,
      PoseLandmarkType.leftElbow,
      PoseLandmarkType.rightElbow,
      PoseLandmarkType.leftWrist,
      PoseLandmarkType.rightWrist,
      PoseLandmarkType.leftHip,
      PoseLandmarkType.rightHip,
      PoseLandmarkType.leftKnee,
      PoseLandmarkType.rightKnee,
      PoseLandmarkType.leftAnkle,
      PoseLandmarkType.rightAnkle,
    ];

    Offset? scaled(PoseLandmarkType type) {
      final landmark = pose.landmarks[type];
      if (landmark == null) {
        return null;
      }
      return Offset(
        (landmark.x / imageSize.width) * size.width,
        (landmark.y / imageSize.height) * size.height,
      );
    }

    final connections = <(PoseLandmarkType, PoseLandmarkType)>[
      (PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder),
      (PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow),
      (PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist),
      (PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow),
      (PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist),
      (PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip),
      (PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip),
      (PoseLandmarkType.leftHip, PoseLandmarkType.rightHip),
      (PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee),
      (PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle),
      (PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee),
      (PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle),
    ];

    for (final connection in connections) {
      final start = scaled(connection.$1);
      final end = scaled(connection.$2);
      if (start != null && end != null) {
        canvas.drawLine(start, end, linePaint);
      }
    }

    for (final type in points) {
      final point = scaled(type);
      if (point != null) {
        canvas.drawCircle(point, 5, pointPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PoseOverlayPainter oldDelegate) {
    return oldDelegate.pose != pose ||
        oldDelegate.imageSize != imageSize ||
        oldDelegate.accent != accent;
  }
}
