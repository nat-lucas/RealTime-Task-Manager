import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realtime_task_manager/core/theme/cosmic_theme.dart';
import 'package:realtime_task_manager/features/tasks/data/models/task.dart';
import 'package:realtime_task_manager/features/tasks/presentation/widgets/empty_state.dart';
import 'package:realtime_task_manager/features/tasks/presentation/widgets/filter_bar.dart';
import 'package:realtime_task_manager/features/tasks/presentation/widgets/task_card.dart';

/// A minimal harness mirroring the home screen's filter + list logic so the
/// presentation widgets can be exercised without the database or GetX.
class _ListHarness extends StatefulWidget {
  const _ListHarness({required this.tasks});

  final List<Task> tasks;

  @override
  State<_ListHarness> createState() => _ListHarnessState();
}

class _ListHarnessState extends State<_ListHarness> {
  String _status = 'All';
  String _category = 'All';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.tasks
        .where((task) {
          final matchStatus = switch (_status) {
            'To Do' => task.status == 'Todo',
            'In Progress' => task.status == 'InProgress',
            'Completed' => task.status == 'Done',
            _ => true,
          };
          final matchCategory =
              _category == 'All' || task.category == _category;
          return matchStatus && matchCategory;
        })
        .toList(growable: false);

    return MaterialApp(
      theme: buildCosmicTheme(),
      home: Scaffold(
        body: Column(
          children: [
            FilterBar(
              selectedStatus: _status,
              onStatusSelected: (s) => setState(() => _status = s),
              selectedCategory: _category,
              onCategorySelected: (c) => setState(() => _category = c),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? EmptyState(
                      hasTasksAtAll: widget.tasks.isNotEmpty,
                      selectedStatus: _status,
                      selectedCategory: _category,
                    )
                  : ListView(
                      children: [
                        for (final task in filtered)
                          TaskCard(
                            task: task,
                            onToggleComplete: () {},
                            onCycleStatus: () {},
                            onDelete: () {},
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

Task _task(
  String id, {
  required String title,
  String status = 'Todo',
  String category = 'Work',
}) {
  return Task(
    id: id,
    title: title,
    status: status,
    category: category,
    createdAt: 0,
    updatedAt: 0,
  );
}

void main() {
  testWidgets('renders a card per task', (tester) async {
    await tester.pumpWidget(
      _ListHarness(
        tasks: [
          _task('1', title: 'Alpha'),
          _task('2', title: 'Beta', status: 'Done'),
        ],
      ),
    );

    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);
    expect(find.byKey(const Key('task_item_card_1')), findsOneWidget);
    expect(find.byKey(const Key('task_item_card_2')), findsOneWidget);
  });

  testWidgets('status filter narrows the visible tasks', (tester) async {
    await tester.pumpWidget(
      _ListHarness(
        tasks: [
          _task('1', title: 'Alpha', status: 'Todo'),
          _task('2', title: 'Beta', status: 'Done'),
        ],
      ),
    );

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();

    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);
  });

  testWidgets('category filter narrows the visible tasks', (tester) async {
    await tester.pumpWidget(
      _ListHarness(
        tasks: [
          _task('1', title: 'Alpha', category: 'Work'),
          _task('2', title: 'Beta', category: 'Health'),
        ],
      ),
    );

    await tester.tap(find.text('Health'));
    await tester.pumpAndSettle();

    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);
  });

  testWidgets('shows the filtered empty state when nothing matches', (
    tester,
  ) async {
    await tester.pumpWidget(
      _ListHarness(
        tasks: [_task('1', title: 'Alpha', status: 'Todo')],
      ),
    );

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();

    expect(find.text('No Matching Tasks'), findsOneWidget);
  });

  testWidgets('shows celestial silence when there are no tasks', (
    tester,
  ) async {
    await tester.pumpWidget(const _ListHarness(tasks: []));

    expect(find.text('Celestial Silence'), findsOneWidget);
  });
}
