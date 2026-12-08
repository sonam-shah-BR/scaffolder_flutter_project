import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../due_date.dart';
import 'tasknest_api.dart';

/// `TaskStatus`: `open` or `done`.
enum TaskStatus {
  open,
  done;

  /// The status named [name], or `null` when the API sent something undocumented.
  static TaskStatus? parse(Object? name) =>
      values.where((status) => status.name == name).firstOrNull;
}

/// A documented `Task`, reduced to what the app reads. `description` and `createdAt` are not shown, so not kept.
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.status,
    this.dueDate,
  });

  final String id;
  final String title;
  final TaskStatus status;

  /// The optional `dueDate` (a calendar date, no time zone).
  final DueDate? dueDate;

  Task withStatus(TaskStatus value) =>
      Task(id: id, title: title, status: value, dueDate: dueDate);

  /// Narrows a decoded `Task`: `id`, `title` and a documented `status` are required, `dueDate` is absent, `null`
  /// or a valid `date`. Anything else is `null`, not a crash.
  static Task? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'];
    final title = json['title'];
    final status = TaskStatus.parse(json['status']);
    final due = json['dueDate'];
    if (id is! String || id.isEmpty || title is! String || status == null) {
      return null;
    }
    final DueDate? dueDate;
    if (due == null) {
      dueDate = null;
    } else if (due is String && DueDate.tryParse(due) != null) {
      dueDate = DueDate.tryParse(due);
    } else {
      return null;
    }
    return Task(id: id, title: title, status: status, dueDate: dueDate);
  }
}

/// A documented `TaskPage`.
class TaskPage {
  const TaskPage({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });

  final List<Task> items;
  final int page;
  final int limit;
  final int total;

  /// Narrows a decoded `TaskPage`; one invalid task makes the whole page invalid (`null`).
  static TaskPage? fromJson(Object? json) {
    if (json case {
      'items': final List<Object?> rawItems,
      'page': final int page,
      'limit': final int limit,
      'total': final int total,
    }) {
      final items = <Task>[];
      for (final raw in rawItems) {
        final task = Task.fromJson(raw);
        if (task == null) return null;
        items.add(task);
      }
      return TaskPage(items: items, page: page, limit: limit, total: total);
    }
    return null;
  }
}

/// What an authenticated TaskNest request came to.
sealed class ApiResult<T> {
  const ApiResult();
}

/// The documented success, with its narrowed body.
final class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.value);

  final T value;
}

/// 401: the session has ended (the [http.Client] in use has already reported it).
final class ApiUnauthorized<T> extends ApiResult<T> {
  const ApiUnauthorized();
}

/// Any other status, a timeout, no connection, or a body that is not the documented shape.
final class ApiFailure<T> extends ApiResult<T> {
  const ApiFailure();
}

/// The task operations FEAT-003 lists: `GET /tasks` and `PATCH /tasks/{taskId}`. [client] must be the
/// authenticated client, which adds the token and ends the session on a 401. Never throws.
class TasksApi {
  TasksApi({
    required this.client,
    required this.baseUrl,
    this.timeout = const Duration(seconds: 15),
  });

  final http.Client client;
  final Uri baseUrl;
  final Duration timeout;

  /// `GET /tasks`: one page of the user's tasks, newest first; [status] `null` lists every task.
  Future<ApiResult<TaskPage>> listTasks({
    required int page,
    required int limit,
    TaskStatus? status,
  }) => _send(
    () => client.get(
      apiEndpoint(baseUrl, '/tasks', {
        'page': '$page',
        'limit': '$limit',
        'status': ?status?.name,
      }),
      headers: const {'Accept': 'application/json'},
    ),
    TaskPage.fromJson,
  );

  /// `PATCH /tasks/{taskId}` with a `TaskUpdate` holding only [status]; the answer is the updated `Task`.
  Future<ApiResult<Task>> updateStatus(String taskId, TaskStatus status) =>
      _send(
        () => client.patch(
          apiEndpoint(baseUrl, '/tasks/${Uri.encodeComponent(taskId)}'),
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'status': status.name}),
        ),
        Task.fromJson,
      );

  Future<ApiResult<T>> _send<T>(
    Future<http.Response> Function() request,
    T? Function(Object? json) parse,
  ) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on TimeoutException {
      return ApiFailure<T>();
    } on http.ClientException {
      return ApiFailure<T>();
    }
    if (response.statusCode == 401) return ApiUnauthorized<T>();
    if (response.statusCode != 200) return ApiFailure<T>();
    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      return ApiFailure<T>();
    }
    final value = parse(decoded);
    return value == null ? ApiFailure<T>() : ApiSuccess<T>(value);
  }
}
