import 'package:flexeon/providers/app_controller.dart';
import 'package:flexeon/widgets/exercise_card.dart';
import 'package:flexeon/widgets/pain_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final _noteController = TextEditingController();
  int _painLevel = 3;
  bool _seeded = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = ref.watch(appControllerProvider);
    final profile = controller.profile;
    final user = controller.currentUser;
    final latestPain = controller.painLogs.isNotEmpty
        ? controller.painLogs.last.painLevel
        : profile?.painBaseline;

    if (!_seeded) {
      _painLevel = latestPain ?? 3;
      _seeded = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            onPressed: controller.isBusy ? null : controller.signOut,
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sign out',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: ref.read(appControllerProvider).refreshDashboard,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.surface,
                    theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.45,
                    ),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back, ${user?.firstName ?? 'patient'}',
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    profile == null
                        ? 'Complete your profile so the rehab plan can adapt to your injury.'
                        : 'Today is a good day to log pain, complete a guided set, and keep your recovery trend moving forward.',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _StatusChip(
                        label: profile?.injury ?? 'Profile pending',
                        icon: Icons.healing_outlined,
                      ),
                      _StatusChip(
                        label:
                            '${controller.sessions.length} sessions recorded',
                        icon: Icons.analytics_outlined,
                      ),
                      _StatusChip(
                        label: '${controller.painLogs.length} pain check-ins',
                        icon: Icons.monitor_heart_outlined,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Daily feedback', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 16),
                  PainSlider(
                    value: _painLevel,
                    label: 'How does your pain feel right now?',
                    onChanged: (value) => setState(() => _painLevel = value),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _noteController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'How did therapy feel today?',
                      hintText:
                          'Note stiffness, confidence, swelling, or any wins.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: controller.isBusy ? null : _savePainLog,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(
                        controller.isBusy ? 'Saving...' : 'Save daily check-in',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text('Exercises', style: theme.textTheme.titleLarge),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => context.go('/data'),
                  icon: const Icon(Icons.show_chart_rounded),
                  label: const Text('View analytics'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (controller.exercises.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Text(
                  'No exercises loaded yet. Once Supabase is connected, the dashboard will pull your recommended routine list automatically.',
                  style: theme.textTheme.bodyLarge,
                ),
              )
            else
              for (final exercise in controller.exercises) ...[
                ExerciseCard(
                  exercise: exercise,
                  onTap: () => context.go('/exercise/${exercise.id}'),
                ),
                const SizedBox(height: 14),
              ],
          ],
        ),
      ),
    );
  }

  Future<void> _savePainLog() async {
    await ref
        .read(appControllerProvider)
        .logPain(painLevel: _painLevel, note: _noteController.text.trim());

    if (!mounted) {
      return;
    }

    final error = ref.read(appControllerProvider).errorMessage;
    if (error == null) {
      _noteController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Daily pain check-in saved.')),
      );
    }
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.55,
        ),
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
