import 'package:flutter/material.dart';

import '../../../../core/theme/cosmic_theme.dart';
import '../../data/models/task.dart';

/// Statistics row: an animated focus card plus a per-status count card.
class StatsPanel extends StatelessWidget {
  /// Creates the stats panel for [tasks].
  const StatsPanel({required this.tasks, super.key});

  /// The active tasks the statistics are computed from.
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final todoCount = tasks.where((t) => t.status == 'Todo').length;
    final progressCount = tasks.where((t) => t.status == 'InProgress').length;
    final doneCount = tasks.where((t) => t.status == 'Done').length;
    final ratio = total > 0 ? doneCount / total : 0.0;

    return SizedBox(
      height: 110,
      child: Row(
        children: [
          Expanded(
            flex: 13,
            child: _FocusCard(ratio: ratio, done: doneCount, total: total),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 10,
            child: _CountsCard(
              todo: todoCount,
              progress: progressCount,
              done: doneCount,
            ),
          ),
        ],
      ),
    );
  }
}

class _FocusCard extends StatelessWidget {
  const _FocusCard({
    required this.ratio,
    required this.done,
    required this.total,
  });

  final double ratio;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return _CosmicCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Overall Focus',
                  style: TextStyle(
                    fontSize: 12,
                    color: CosmicColors.textMed,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${(ratio * 100).toInt()}% Done',
                  style: const TextStyle(
                    fontSize: 13,
                    color: CosmicColors.tealPrimary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: ratio),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutBack,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value.clamp(0.0, 1.0),
                  minHeight: 10,
                  color: CosmicColors.tealPrimary,
                  backgroundColor: CosmicColors.deepMidnight,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '$done of $total completed tasks',
              style: const TextStyle(fontSize: 11, color: CosmicColors.textMed),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountsCard extends StatelessWidget {
  const _CountsCard({
    required this.todo,
    required this.progress,
    required this.done,
  });

  final int todo;
  final int progress;
  final int done;

  @override
  Widget build(BuildContext context) {
    return _CosmicCard(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _StatMicroRow(
              label: 'To Do',
              count: todo,
              dotColor: CosmicColors.highlightAmber,
            ),
            _StatMicroRow(
              label: 'Progress',
              count: progress,
              dotColor: CosmicColors.violetSecondary,
            ),
            _StatMicroRow(
              label: 'Completed',
              count: done,
              dotColor: CosmicColors.tealPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatMicroRow extends StatelessWidget {
  const _StatMicroRow({
    required this.label,
    required this.count,
    required this.dotColor,
  });

  final String label;
  final int count;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: CosmicColors.textMed),
            ),
          ],
        ),
        Text(
          '$count',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: CosmicColors.textHigh,
          ),
        ),
      ],
    );
  }
}

/// A bordered surface card shared by the stats widgets.
class _CosmicCard extends StatelessWidget {
  const _CosmicCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CosmicColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CosmicColors.cardBorder),
      ),
      child: child,
    );
  }
}
