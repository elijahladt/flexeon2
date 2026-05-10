import 'package:flexeon/models/session_model.dart';
import 'package:flexeon/providers/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key, required this.sessionId, this.sessionDraft});

  final String sessionId;
  final SessionModel? sessionDraft;

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _summaryController = TextEditingController();
  bool _seeded = false;

  @override
  void dispose() {
    _summaryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = ref.watch(appControllerProvider);
    final session =
        widget.sessionDraft ?? controller.sessionById(widget.sessionId);

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Feedback')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'The session data is not available yet. Start an exercise from the dashboard and finish a set to review form feedback here.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
      );
    }

    if (!_seeded) {
      _summaryController.text = session.feedbackSummary.isEmpty
          ? 'Great consistency overall. Keep breathing steadily and focus on controlled tempo through the full range.'
          : session.feedbackSummary;
      _seeded = true;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Session feedback')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.exerciseName,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricTile(
                          title: 'Accuracy',
                          value: '${session.formScore.round()}%',
                          icon: Icons.gesture_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricTile(
                          title: 'Reps',
                          value: session.reps.toString(),
                          icon: Icons.repeat_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricTile(
                          title: 'Time',
                          value: '${session.durationSeconds}s',
                          icon: Icons.timer_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Session summary', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _summaryController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText:
                          'Summarize posture quality, confidence, and the next coaching note.',
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: controller.isBusy
                          ? null
                          : () => _save(session),
                      icon: const Icon(Icons.cloud_upload_outlined),
                      label: Text(
                        controller.isBusy
                            ? 'Saving results...'
                            : 'Save session results',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save(SessionModel session) async {
    final updated = session.copyWith(
      feedbackSummary: _summaryController.text.trim(),
      isDraft: false,
    );

    await ref.read(appControllerProvider).completeSession(updated);

    if (!mounted) {
      return;
    }

    final error = ref.read(appControllerProvider).errorMessage;
    if (error == null) {
      context.go('/dashboard');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session results saved to history.')),
      );
    }
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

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
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text(title, style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(value, style: theme.textTheme.titleLarge),
        ],
      ),
    );
  }
}
