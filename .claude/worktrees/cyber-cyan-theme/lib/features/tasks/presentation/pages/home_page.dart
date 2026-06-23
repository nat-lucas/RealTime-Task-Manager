import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../rooms/presentation/widgets/sync_panel.dart';
import '../controllers/task_controller.dart';
import '../widgets/add_edit_task_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_bar.dart';
import '../widgets/search_field.dart';
import '../widgets/search_results_view.dart';
import '../widgets/stats_row.dart';
import '../widgets/sync_status_line.dart';
import '../widgets/task_list_view.dart';

/// Width past which the content column is centered and capped.
const double _kWideBreakpoint = 700;

/// Maximum content width on wide layouts.
const double _kMaxContentWidth = 600;

/// The example task suggested in the empty state.
const String _kExampleTitle = 'Buy groceries';

/// Overflow-menu destinations.
enum _HomeMenu { archive, settings }

/// The primary task surface: stats, filters, search, list, and the add FAB.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TaskController _controller = Get.find<TaskController>();
  final TextEditingController _searchText = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _searchOpen = false;

  @override
  void dispose() {
    _searchText.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _searchOpen = true);
    _searchFocus.requestFocus();
  }

  void _closeSearch() {
    setState(() => _searchOpen = false);
    _searchText.clear();
    _controller.setSearchQuery('');
  }

  void _toggleSearch() => _searchOpen ? _closeSearch() : _openSearch();

  void _newTask() => AddEditTaskSheet.show(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shortcuts = _buildShortcuts(l10n);
    final isMac = !kIsWeb && Platform.isMacOS;
    if (isMac) {
      return PlatformMenuBar(menus: _macMenus(l10n), child: shortcuts);
    }
    return shortcuts;
  }

  List<PlatformMenuItem> _macMenus(AppLocalizations l10n) => [
    PlatformMenu(
      label: l10n.menuFile,
      menus: [
        PlatformMenuItem(
          label: l10n.actionNewTask,
          shortcut: const SingleActivator(LogicalKeyboardKey.keyN, meta: true),
          onSelected: _newTask,
        ),
      ],
    ),
    PlatformMenu(
      label: l10n.menuEdit,
      menus: [
        PlatformMenuItem(
          label: l10n.actionUndo,
          shortcut: const SingleActivator(LogicalKeyboardKey.keyZ, meta: true),
          onSelected: _controller.undoLastDelete,
        ),
      ],
    ),
    PlatformMenu(
      label: l10n.menuView,
      menus: [
        PlatformMenuItem(
          label: l10n.menuShowArchive,
          onSelected: () => Get.toNamed<void>(AppRoutes.archive),
        ),
      ],
    ),
  ];

  Widget _buildShortcuts(AppLocalizations l10n) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, meta: true): _newTask,
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): _newTask,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): _openSearch,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _openSearch,
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true): _openSearch,
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            _openSearch,
        const SingleActivator(LogicalKeyboardKey.keyZ, meta: true):
            _controller.undoLastDelete,
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true):
            _controller.undoLastDelete,
        const SingleActivator(LogicalKeyboardKey.escape): _closeSearch,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              l10n.appTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            actions: [
              IconButton(
                tooltip: l10n.actionSearch,
                onPressed: _toggleSearch,
                icon: Icon(_searchOpen ? Icons.search_off : Icons.search),
              ),
              IconButton(
                tooltip: l10n.a11yOpenSync,
                onPressed: SyncPanel.show,
                icon: const Icon(Icons.sync),
              ),
              PopupMenuButton<_HomeMenu>(
                tooltip: l10n.a11yOpenMenu,
                onSelected: (value) => switch (value) {
                  _HomeMenu.archive => Get.toNamed<void>(AppRoutes.archive),
                  _HomeMenu.settings => Get.toNamed<void>(AppRoutes.settings),
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _HomeMenu.archive,
                    child: Text(l10n.menuArchive),
                  ),
                  PopupMenuItem(
                    value: _HomeMenu.settings,
                    child: Text(l10n.menuSettings),
                  ),
                ],
              ),
            ],
          ),
          floatingActionButton: Semantics(
            label: l10n.a11yNewTask,
            button: true,
            child: FloatingActionButton(
              onPressed: _newTask,
              child: const Icon(Icons.add),
            ),
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= _kWideBreakpoint;
                final content = _HomeBody(
                  controller: _controller,
                  searchOpen: _searchOpen,
                  searchText: _searchText,
                  searchFocus: _searchFocus,
                  onSearchChanged: _controller.setSearchQuery,
                  onSearchClear: _closeSearch,
                  onAddExample: () =>
                      _controller.createTask(title: _kExampleTitle),
                );
                if (!wide) return content;
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _kMaxContentWidth,
                    ),
                    child: content,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({
    required this.controller,
    required this.searchOpen,
    required this.searchText,
    required this.searchFocus,
    required this.onSearchChanged,
    required this.onSearchClear,
    required this.onAddExample,
  });

  final TaskController controller;
  final bool searchOpen;
  final TextEditingController searchText;
  final FocusNode searchFocus;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchClear;
  final VoidCallback onAddExample;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.sm),
          const SyncStatusLine(),
          const SizedBox(height: AppSpacing.md),
          StatsRow(controller: controller),
          const SizedBox(height: AppSpacing.lg),
          if (searchOpen) ...[
            SearchField(
              controller: searchText,
              focusNode: searchFocus,
              onChanged: onSearchChanged,
              onClear: onSearchClear,
            ),
            const SizedBox(height: AppSpacing.lg),
          ] else ...[
            FilterBar(controller: controller),
            const SizedBox(height: AppSpacing.lg),
          ],
          Expanded(
            child: Obx(() {
              if (searchOpen && controller.searchQuery.value.isNotEmpty) {
                return SearchResultsView(controller: controller);
              }
              if (controller.filteredTasks.isEmpty) {
                return EmptyState(
                  exampleTitle: _kExampleTitle,
                  onAddExample: onAddExample,
                );
              }
              return TaskListView(controller: controller);
            }),
          ),
        ],
      ),
    );
  }
}
