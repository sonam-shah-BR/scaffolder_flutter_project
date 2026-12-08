import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hello_scaffold/api/tasks_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/tasknest_fake.dart';

const String _id = '0b6a3c1e-0001-4c1a-9f00-000000000001';

TasksApi _api(Future<http.Response> Function(http.Request) handler) =>
    TasksApi(client: MockClient(handler), baseUrl: testBaseUrl);

void main() {
  group('GET /tasks', () {
    test('sends page, limit and status as query parameters', () async {
      late http.Request sent;
      final api = _api((request) async {
        sent = request;
        return taskPageResponse(const []);
      });

      await api.listTasks(page: 3, limit: 20, status: TaskStatus.done);

      expect(sent.method, 'GET');
      expect(
        sent.url.toString(),
        '$testBaseUrl/tasks?page=3&limit=20&status=done',
      );
    });

    test('works with a base URL that ends in a slash', () async {
      late http.Request sent;
      final api = TasksApi(
        client: MockClient((request) async {
          sent = request;
          return taskPageResponse(const []);
        }),
        baseUrl: Uri.parse('$testBaseUrl/'),
      );

      await api.listTasks(page: 1, limit: 20);

      expect(sent.url.toString(), '$testBaseUrl/tasks?page=1&limit=20');
    });

    test('narrows a documented TaskPage', () async {
      final api = _api(
        (_) async => taskPageResponse(
          [taskJson(id: _id, title: 'Buy groceries', dueDate: '2026-12-05')],
          page: 2,
          total: 21,
        ),
      );

      final result = await api.listTasks(page: 2, limit: 20);

      final page = (result as ApiSuccess<TaskPage>).value;
      expect(page.page, 2);
      expect(page.limit, 20);
      expect(page.total, 21);
      final task = page.items.single;
      expect(task.id, _id);
      expect(task.title, 'Buy groceries');
      expect(task.status, TaskStatus.open);
      expect(task.dueDate?.label, '5 Dec 2026');
    });

    test('a 401 is ApiUnauthorized', () async {
      final api = _api(
        (_) async => errorResponse(401, 'UNAUTHORIZED', 'Missing token'),
      );

      expect(
        await api.listTasks(page: 1, limit: 20),
        isA<ApiUnauthorized<TaskPage>>(),
      );
    });

    test('a 500 is ApiFailure', () async {
      final api = _api(
        (_) async => errorResponse(500, 'SERVER_ERROR', 'Unexpected error'),
      );

      expect(
        await api.listTasks(page: 1, limit: 20),
        isA<ApiFailure<TaskPage>>(),
      );
    });

    test('a timeout is ApiFailure', () async {
      final api = TasksApi(
        client: MockClient((_) => Completer<http.Response>().future),
        baseUrl: testBaseUrl,
        timeout: const Duration(milliseconds: 10),
      );

      expect(
        await api.listTasks(page: 1, limit: 20),
        isA<ApiFailure<TaskPage>>(),
      );
    });
  });

  group('PATCH /tasks/{taskId}', () {
    test('sends a TaskUpdate with only status and narrows the Task', () async {
      late http.Request sent;
      final api = _api((request) async {
        sent = request;
        return jsonResponse(
          200,
          taskJson(id: _id, title: 'Buy groceries', status: 'done'),
        );
      });

      final result = await api.updateStatus(_id, TaskStatus.done);

      expect(sent.method, 'PATCH');
      expect(sent.url.toString(), '$testBaseUrl/tasks/$_id');
      expect(jsonDecode(sent.body), {'status': 'done'});
      final task = (result as ApiSuccess<Task>).value;
      expect(task.status, TaskStatus.done);
      expect(task.dueDate, isNull);
    });

    test('a 404 is ApiFailure', () async {
      final api = _api(
        (_) async => errorResponse(404, 'NOT_FOUND', 'Task not found'),
      );

      expect(
        await api.updateStatus(_id, TaskStatus.open),
        isA<ApiFailure<Task>>(),
      );
    });
  });

  group('Task.fromJson', () {
    final valid = taskJson(id: _id, title: 'Buy groceries');

    test('accepts a task without dueDate or createdAt', () {
      final json = {...valid}..remove('createdAt');
      expect(Task.fromJson(json), isNotNull);
    });

    for (final MapEntry(key: name, value: json) in <String, Object?>{
      'not an object': 'Buy groceries',
      'no id': {...valid}..remove('id'),
      'an empty id': {...valid, 'id': ''},
      'a title that is not text': {...valid, 'title': 7},
      'no status': {...valid}..remove('status'),
      'an unknown status': {...valid, 'status': 'archived'},
      'a due date that is not text': {...valid, 'dueDate': 20261205},
      'a due date with a time': {...valid, 'dueDate': '2026-12-05T00:00:00Z'},
    }.entries) {
      test('refuses $name', () => expect(Task.fromJson(json), isNull));
    }
  });

  group('TaskPage.fromJson', () {
    test('refuses a page whose total is not a number', () {
      expect(
        TaskPage.fromJson({
          'items': <Object?>[],
          'page': 1,
          'limit': 20,
          'total': '0',
        }),
        isNull,
      );
    });
  });
}
