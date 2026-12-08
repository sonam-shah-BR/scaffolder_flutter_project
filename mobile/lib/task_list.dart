import 'package:material_ui/material_ui.dart';

import 'api/tasks_api.dart';

/// The filters of `My tasks`.
enum TaskFilter {
  all('All', null),
  open('Open', TaskStatus.open),
  done('Done', TaskStatus.done);

  const TaskFilter(this.label, this.status);

  final String label;

  /// The `status` sent for this filter; `null` sends none.
  final TaskStatus? status;
}

/// Where the first page of the list stands.
enum TaskListPhase { loading, loaded, failed }

/// What a refresh, a next page or a status change came to. Only [failed] is shown to the user: after
/// [sessionEnded] Login replaces the screen, and [skipped] sent nothing.
enum TaskListOutcome { succeeded, failed, sessionEnded, skipped }

/// The state of the task list on `My tasks` and every change to it: the first page per filter, next pages,
/// pull to refresh, and marking done or reopening. Screens only draw it.
class TaskListController extends ChangeNotifier {
  TaskListController(this._api, {this.pageSize = 20});

  final TasksApi _api;

  /// The `limit` asked for.
  final int pageSize;

  TaskFilter _filter = TaskFilter.all;
  TaskListPhase _phase = TaskListPhase.loading;
  List<Task> _tasks = const [];
  bool _loadingMore = false;
  final Set<String> _updating = {};

  int _received = 0;
  int _total = 0;
  int _nextPage = 2;
  bool _lastPageEmpty = false;

  /// Bumped by every first-page load, so an answer for a filter or list no longer shown is dropped.
  int _generation = 0;
  bool _disposed = false;

  TaskFilter get filter => _filter;
  TaskListPhase get phase => _phase;
  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get loadingMore => _loadingMore;

  /// Whether more tasks exist than have been received.
  bool get hasMore => !_lastPageEmpty && _received < _total;

  /// Whether a status change for [taskId] is waiting for its answer.
  bool isUpdating(String taskId) => _updating.contains(taskId);

  /// Loads the first page for the selected filter, showing the loading state.
  Future<void> load() async {
    final generation = _startOver();
    _phase = TaskListPhase.loading;
    _tasks = const [];
    _notify();

    final result = await _firstPage();
    if (generation != _generation) return;
    switch (result) {
      case ApiSuccess(value: final page):
        _takeFirstPage(page);
        _phase = TaskListPhase.loaded;
      case ApiFailure() || ApiUnauthorized():
        _phase = TaskListPhase.failed;
    }
    _notify();
  }

  /// Selects [value] and loads its first page; the selected filter again does nothing.
  Future<void> selectFilter(TaskFilter value) async {
    if (value == _filter) return;
    _filter = value;
    await load();
  }

  /// Loads the first page again for the selected filter, keeping the rows shown until it arrives.
  Future<TaskListOutcome> refresh() async {
    final generation = _startOver();
    _notify();
    final result = await _firstPage();
    if (generation != _generation) return TaskListOutcome.skipped;
    switch (result) {
      case ApiSuccess(value: final page):
        _takeFirstPage(page);
        _phase = TaskListPhase.loaded;
        _notify();
        return TaskListOutcome.succeeded;
      case ApiFailure():
        return TaskListOutcome.failed;
      case ApiUnauthorized():
        return TaskListOutcome.sessionEnded;
    }
  }

  /// Loads the next page while more tasks exist; a failure keeps the rows, and the next call asks again.
  Future<TaskListOutcome> loadMore() async {
    if (_phase != TaskListPhase.loaded || _loadingMore || !hasMore) {
      return TaskListOutcome.skipped;
    }
    final generation = _generation;
    _loadingMore = true;
    _notify();

    final result = await _api.listTasks(
      page: _nextPage,
      limit: pageSize,
      status: _filter.status,
    );
    if (generation != _generation) return TaskListOutcome.skipped;
    _loadingMore = false;
    switch (result) {
      case ApiSuccess(value: final page):
        _tasks = [..._tasks, ...page.items];
        _received += page.items.length;
        _total = page.total;
        _lastPageEmpty = page.items.isEmpty;
        _nextPage++;
        _notify();
        return TaskListOutcome.succeeded;
      case ApiFailure():
        _notify();
        return TaskListOutcome.failed;
      case ApiUnauthorized():
        _notify();
        return TaskListOutcome.sessionEnded;
    }
  }

  /// Marks [task] done or reopens it: the row changes at once and goes back if the API refuses. Under `Open` or
  /// `Done` a task that no longer matches leaves the list.
  Future<TaskListOutcome> toggle(Task task) async {
    if (_updating.contains(task.id)) return TaskListOutcome.skipped;
    final previous = task.status;
    final wanted = previous == TaskStatus.open
        ? TaskStatus.done
        : TaskStatus.open;
    _updating.add(task.id);
    _replace(task.id, (current) => current.withStatus(wanted));
    _notify();

    final result = await _api.updateStatus(task.id, wanted);
    _updating.remove(task.id);
    switch (result) {
      case ApiSuccess(value: final updated):
        final selected = _filter.status;
        if (selected != null && updated.status != selected) {
          _tasks = [
            for (final t in _tasks)
              if (t.id != updated.id) t,
          ];
        } else {
          _replace(task.id, (_) => updated);
        }
        _notify();
        return TaskListOutcome.succeeded;
      case ApiFailure():
        _replace(task.id, (current) => current.withStatus(previous));
        _notify();
        return TaskListOutcome.failed;
      case ApiUnauthorized():
        _notify();
        return TaskListOutcome.sessionEnded;
    }
  }

  int _startOver() {
    _loadingMore = false;
    return ++_generation;
  }

  Future<ApiResult<TaskPage>> _firstPage() =>
      _api.listTasks(page: 1, limit: pageSize, status: _filter.status);

  void _takeFirstPage(TaskPage page) {
    _tasks = page.items;
    _received = page.items.length;
    _total = page.total;
    _nextPage = 2;
    _lastPageEmpty = page.items.isEmpty;
  }

  void _replace(String taskId, Task Function(Task current) change) {
    _tasks = [for (final t in _tasks) t.id == taskId ? change(t) : t];
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
