import 'package:fl_chart/fl_chart.dart';
import 'package:flexeon/models/session_model.dart';
import 'package:flexeon/providers/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class DataScreen extends ConsumerWidget {
  const DataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final controller = ref.watch(appControllerProvider);
    final painLogs = controller.painLogs;
    final sessions = controller.sessions;

    return Scaffold(
      appBar: AppBar(title: const Text('Recovery analytics')),
      body: RefreshIndicator(
        onRefresh: ref.read(appControllerProvider).refreshDashboard,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Text(
              'See how pain, adherence, and form quality are evolving over time.',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            _ChartCard(
              title: 'Pain trend',
              subtitle: 'Daily pain logs from your dashboard check-ins.',
              child: painLogs.isEmpty
                  ? const _EmptyChartState(
                      label:
                          'Save a few pain check-ins to unlock the trend line.',
                    )
                  : SizedBox(
                      height: 220,
                      child: LineChart(
                        LineChartData(
                          minY: 1,
                          maxY: 5,
                          gridData: FlGridData(
                            drawVerticalLine: false,
                            horizontalInterval: 1,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: theme.colorScheme.outline.withValues(
                                alpha: 0.2,
                              ),
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(),
                            rightTitles: const AxisTitles(),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 28,
                                interval: 1,
                                getTitlesWidget: (value, meta) => Text(
                                  value.toInt().toString(),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 1,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index < 0 || index >= painLogs.length) {
                                    return const SizedBox.shrink();
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      DateFormat.Md().format(
                                        painLogs[index].date,
                                      ),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: [
                                for (
                                  var index = 0;
                                  index < painLogs.length;
                                  index++
                                )
                                  FlSpot(
                                    index.toDouble(),
                                    painLogs[index].painLevel.toDouble(),
                                  ),
                              ],
                              isCurved: true,
                              color: theme.colorScheme.primary,
                              barWidth: 4,
                              belowBarData: BarAreaData(
                                show: true,
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.14,
                                ),
                              ),
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, _, __, ___) =>
                                    FlDotCirclePainter(
                                      radius: 4,
                                      color: theme.colorScheme.secondary,
                                      strokeColor: Colors.white,
                                      strokeWidth: 2,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 20),
            _ChartCard(
              title: 'Form performance',
              subtitle: 'Saved session accuracy percentages by exercise.',
              child: sessions.isEmpty
                  ? const _EmptyChartState(
                      label:
                          'Finish an exercise and save the feedback screen to populate this chart.',
                    )
                  : SizedBox(
                      height: 240,
                      child: BarChart(
                        BarChartData(
                          maxY: 100,
                          alignment: BarChartAlignment.spaceAround,
                          gridData: FlGridData(
                            drawVerticalLine: false,
                            horizontalInterval: 20,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: theme.colorScheme.outline.withValues(
                                alpha: 0.2,
                              ),
                              strokeWidth: 1,
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(),
                            rightTitles: const AxisTitles(),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                interval: 20,
                                getTitlesWidget: (value, meta) => Text(
                                  '${value.toInt()}%',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index < 0 || index >= sessions.length) {
                                    return const SizedBox.shrink();
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      _shortExerciseName(sessions[index]),
                                      style: theme.textTheme.bodySmall,
                                      textAlign: TextAlign.center,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: [
                            for (
                              var index = 0;
                              index < sessions.length;
                              index++
                            )
                              BarChartGroupData(
                                x: index,
                                barRods: [
                                  BarChartRodData(
                                    toY: sessions[index].formScore,
                                    width: 22,
                                    borderRadius: BorderRadius.circular(10),
                                    gradient: LinearGradient(
                                      colors: [
                                        theme.colorScheme.primary,
                                        theme.colorScheme.secondary,
                                      ],
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
            ),
            if (sessions.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text('Recent sessions', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              for (final session in sessions.reversed.take(4)) ...[
                _SessionRow(session: session),
                const SizedBox(height: 12),
              ],
            ],
          ],
        ),
      ),
    );
  }

  String _shortExerciseName(SessionModel session) {
    final words = session.exerciseName.split(' ');
    if (words.length == 1) {
      return words.first;
    }
    return '${words.first}\n${words.last}';
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(subtitle, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _EmptyChartState extends StatelessWidget {
  const _EmptyChartState({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});

  final SessionModel session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.6,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.fitness_center_rounded,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(session.exerciseName, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  session.feedbackSummary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Text(
            '${session.formScore.round()}%',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
