import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../api/tasks_api.dart';
import '../session.dart';
import '../task_list.dart';
import 'hello_page.dart';
import 'task_list_view.dart';

enum _MenuAction { logOut, openGreeting }

/// The signed-in screen: the `My tasks` top bar with its overflow menu, and the user's tasks below it.
class MyTasksPage extends StatefulWidget {
  const MyTasksPage({required this.session, required this.title, super.key});

  final Session session;

  /// The title of the greeting screen it opens.
  final String title;

  @override
  State<MyTasksPage> createState() => _MyTasksPageState();
}

class _MyTasksPageState extends State<MyTasksPage> {
  late final TaskListController _tasks = TaskListController(
    widget.session.tasks,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_tasks.load());
  }

  @override
  void dispose() {
    _tasks.dispose();
    super.dispose();
  }

  void _choose(_MenuAction action) {
    switch (action) {
      case _MenuAction.logOut:
        unawaited(widget.session.logOut());
      case _MenuAction.openGreeting:
        unawaited(
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => HelloPage(title: widget.title),
            ),
          ),
        );
    }
  }

  void _say(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Shows [message] when [outcome] failed; other outcomes show nothing.
  void _report(TaskListOutcome outcome, String message) {
    if (outcome == TaskListOutcome.failed && mounted) _say(message);
  }

  void _addTask() => _say('Adding tasks is not available yet.');

  Future<void> _refresh() async =>
      _report(await _tasks.refresh(), 'Could not load tasks');

  Future<void> _loadMore() async =>
      _report(await _tasks.loadMore(), 'Could not load more tasks');

  Future<void> _toggle(Task task) async =>
      _report(await _tasks.toggle(task), 'Could not update task');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Semantics(header: true, child: const Text('My tasks')),
        actions: [
          PopupMenuButton<_MenuAction>(
            tooltip: 'More options',
            icon: const Icon(Icons.more_horiz),
            onSelected: _choose,
            itemBuilder: (_) => const [
              PopupMenuItem(value: _MenuAction.logOut, child: Text('Log out')),
              PopupMenuItem(
                value: _MenuAction.openGreeting,
                child: Text('Open greeting'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: TaskListView(
          controller: _tasks,
          onRefresh: _refresh,
          onLoadMore: () => unawaited(_loadMore()),
          onToggle: (task) => unawaited(_toggle(task)),
          onAddTask: _addTask,
        ),
      ),
      floatingActionButton: ListenableBuilder(
        listenable: _tasks,
        builder: (context, _) => _showsAddButton
            ? FloatingActionButton(
                onPressed: _addTask,
                child: const Icon(Icons.add, semanticLabel: 'Add task'),
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  /// The `+` button shows with the list and the filtered-empty state, as in the mockups; the empty state has its own
  /// `Add task` button, and loading and the load error have none.
  bool get _showsAddButton =>
      _tasks.phase == TaskListPhase.loaded &&
      (_tasks.tasks.isNotEmpty || _tasks.filter != TaskFilter.all);
}
