import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:hello_scaffold/ui/task_row.dart';
import 'package:material_ui/material_ui.dart';

import '../support/tasknest_fake.dart';

const String _groceriesId = '0b6a3c1e-0001-4c1a-9f00-000000000001';
const String _billId = '0b6a3c1e-0002-4c1a-9f00-000000000002';
const String _ticketsId = '0b6a3c1e-0003-4c1a-9f00-000000000003';

final Map<String, Object?> _groceries = taskJson(
  id: _groceriesId,
  title: 'Buy groceries',
  dueDate: '2026-12-05',
);
final Map<String, Object?> _bill = taskJson(
  id: _billId,
  title: 'Pay electricity bill',
  dueDate: '2026-11-30',
);
final Map<String, Object?> _tickets = taskJson(
  id: _ticketsId,
  title: 'Book train tickets',
  status: 'done',
);

/// The three tasks of the mockup, newest first, as the API returns them.
final List<Map<String, Object?>> _mockupTasks = [_groceries, _bill, _tickets];

/// [task] with [status], as `PATCH` answers it.
http.Response _updated(Map<String, Object?> task, String status) =>
    jsonResponse(200, {...task, 'status': status});

/// `count` open tasks titled `Task 1` ... `Task <count>`.
List<Map<String, Object?>> _numberedTasks(int count) => [
  for (var i = 1; i <= count; i++)
    taskJson(
      id: '0b6a3c1e-1000-4c1a-9f00-${i.toString().padLeft(12, '0')}',
      title: 'Task $i',
    ),
];

/// Answers `GET /tasks` with [list] and `PATCH` with [update]; anything else as by default.
Future<http.Response> Function(http.Request) _answer({
  Future<http.Response> Function(http.Request)? list,
  Future<http.Response> Function(http.Request)? update,
}) => (request) {
  if (isListTasks(request) && list != null) return list(request);
  if (isUpdateTask(request) && update != null) return update(request);
  return defaultAnswer(request);
};

/// Lists tasks by the request's `status` from [all], 20 a page, as the API would.
Future<http.Response> Function(http.Request) _serve(
  List<Map<String, Object?>> all,
) => (request) async {
  final status = request.url.queryParameters['status'];
  final matching = [
    for (final task in all)
      if (status == null || task['status'] == status) task,
  ];
  final page = int.parse(request.url.queryParameters['page'] ?? '1');
  final limit = int.parse(request.url.queryParameters['limit'] ?? '20');
  final start = (page - 1) * limit;
  final items = matching.skip(start).take(limit).toList();
  return taskPageResponse(
    items,
    page: page,
    limit: limit,
    total: matching.length,
  );
};

/// Opens the app signed in, with the API answering through [api.handler].
Future<MemoryTokenStore> _openTasks(
  WidgetTester tester,
  FakeTaskNest api,
) async {
  final store = MemoryTokenStore(testToken);
  await startApp(tester, buildSession(api, store));
  return store;
}

/// A fake whose `GET /tasks` serves [tasks].
FakeTaskNest _apiWith(List<Map<String, Object?>> tasks) =>
    FakeTaskNest()..handler = _answer(list: _serve(tasks));

Finder _rowOf(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(TaskRow));

Finder _checkboxOf(String title) =>
    find.descendant(of: _rowOf(title), matching: find.byType(Checkbox));

bool? _ticked(WidgetTester tester, String title) =>
    tester.widget<Checkbox>(_checkboxOf(title)).value;

Finder _filter(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate(
    (w) => w is FilledButton || w is OutlinedButton,
  ),
);

Finder get _addTaskFab => find.byType(FloatingActionButton);
Finder get _taskList => find.byType(CustomScrollView);
Finder get _loadingTasks => find.bySemanticsLabel('Loading tasks');

Future<void> _tapFilter(WidgetTester tester, String label) async {
  await tester.tap(_filter(label));
  await tester.pumpAndSettle();
}

/// Scrolls to the end of the list, without waiting for any answer.
Future<void> _scrollToEnd(WidgetTester tester) async {
  await tester.drag(_taskList, const Offset(0, -20000));
  await tester.pump();
}

Future<void> _pullToRefresh(WidgetTester tester) async {
  await tester.fling(_taskList, const Offset(0, 400), 1000);
  await tester.pumpAndSettle();
}

void _expectAtLeast48(WidgetTester tester, Finder finder) {
  expect(finder, findsWidgets);
  for (final element in finder.evaluate()) {
    final size = tester.getSize(find.byElementPredicate((e) => e == element));
    expect(size.width, greaterThanOrEqualTo(48), reason: '$element width');
    expect(size.height, greaterThanOrEqualTo(48), reason: '$element height');
  }
}

String _statusSent(http.Request request) =>
    (jsonDecode(request.body) as Map<String, Object?>)['status']! as String;

void main() {
  group('Loading and showing tasks', () {
    testWidgets('AC-001: a loading state shows while the first page loads', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final page = Completer<http.Response>();
      final api = FakeTaskNest()..handler = _answer(list: (_) => page.future);
      await startApp(tester, buildSession(api, MemoryTokenStore(testToken)));

      expect(myTasksTitle, findsOneWidget);
      expect(_loadingTasks, findsOneWidget);
      expect(find.byType(Checkbox), findsNothing);
      expect(find.text('No tasks yet'), findsNothing);

      page.complete(taskPageResponse(_mockupTasks));
      await tester.pumpAndSettle();

      expect(_loadingTasks, findsNothing);
      expect(find.text('Buy groceries'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('AC-002: the first page is requested with page 1, limit 20, '
        'no status, and the token', (tester) async {
      final api = _apiWith(_mockupTasks);

      await _openTasks(tester, api);

      final request = api.listRequests.single;
      expect(request.url.toString(), '$testBaseUrl/tasks?page=1&limit=20');
      expect(request.url.queryParameters.containsKey('status'), isFalse);
      expect(request.headers['authorization'], 'Bearer $testToken');
      expect(request.headers['accept'], 'application/json');
    });

    testWidgets('AC-003: rows show title, due date or No due date, and the '
        'done checkbox, in API order', (tester) async {
      await _openTasks(tester, _apiWith(_mockupTasks));

      expect(find.text('Buy groceries'), findsOneWidget);
      expect(find.text('Due 5 Dec 2026'), findsOneWidget);
      expect(find.text('Pay electricity bill'), findsOneWidget);
      expect(find.text('Due 30 Nov 2026'), findsOneWidget);
      expect(find.text('Book train tickets'), findsOneWidget);
      expect(find.text('No due date'), findsOneWidget);

      expect(_ticked(tester, 'Buy groceries'), isFalse);
      expect(_ticked(tester, 'Pay electricity bill'), isFalse);
      expect(_ticked(tester, 'Book train tickets'), isTrue);

      final tops = [
        for (final title in [
          'Buy groceries',
          'Pay electricity bill',
          'Book train tickets',
        ])
          tester.getTopLeft(find.text(title)).dy,
      ];
      expect(tops[0], lessThan(tops[1]));
      expect(tops[1], lessThan(tops[2]));
    });

    testWidgets('AC-003: each checkbox is labelled with its task title', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _openTasks(tester, _apiWith(_mockupTasks));

      expect(
        tester.widget<Checkbox>(_checkboxOf('Buy groceries')).semanticLabel,
        'Buy groceries',
      );
      expect(
        tester.getSemantics(_checkboxOf('Book train tickets')).label,
        'Book train tickets',
      );
      semantics.dispose();
    });

    testWidgets('AC-003: a due date sent as null shows No due date', (
      tester,
    ) async {
      final api = FakeTaskNest()
        ..handler = _answer(
          list: (_) async => taskPageResponse([
            {..._groceries, 'dueDate': null},
          ]),
        );

      await _openTasks(tester, api);

      expect(find.text('Buy groceries'), findsOneWidget);
      expect(find.text('No due date'), findsOneWidget);
    });

    testWidgets('AC-004: no tasks shows No tasks yet and Add task', (
      tester,
    ) async {
      await _openTasks(tester, _apiWith(const []));

      expect(find.text('No tasks yet'), findsOneWidget);
      expect(find.text('Add your first one.'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Add task'), findsOneWidget);
      expect(find.byType(Checkbox), findsNothing);
    });

    testWidgets('AC-005: Add task in the empty state shows the not-available '
        'message', (tester) async {
      final api = _apiWith(const []);
      await _openTasks(tester, api);

      await tester.tap(find.widgetWithText(FilledButton, 'Add task'));
      await tester.pumpAndSettle();

      expect(find.text('Adding tasks is not available yet.'), findsOneWidget);
      expect(myTasksTitle, findsOneWidget);
      expect(api.requests.where((r) => r.method == 'POST'), isEmpty);
    });

    testWidgets('AC-005: the + button on the list shows the not-available '
        'message', (tester) async {
      final semantics = tester.ensureSemantics();
      final api = _apiWith(_mockupTasks);
      await _openTasks(tester, api);

      expect(find.bySemanticsLabel('Add task'), findsOneWidget);
      await tester.tap(_addTaskFab);
      await tester.pumpAndSettle();

      expect(find.text('Adding tasks is not available yet.'), findsOneWidget);
      expect(myTasksTitle, findsOneWidget);
      expect(find.text('Buy groceries'), findsOneWidget);
      expect(api.requests.where((r) => r.method == 'POST'), isEmpty);
      semantics.dispose();
    });
  });

  group('Load errors', () {
    final failures = <String, Future<http.Response> Function(http.Request)>{
      '500': (_) async =>
          errorResponse(500, 'SERVER_ERROR', 'Unexpected error'),
      'an undocumented status': (_) async =>
          errorResponse(503, 'UNAVAILABLE', 'Try later'),
      'no connection': (request) async =>
          throw http.ClientException('Connection refused', request.url),
      'a body that is not JSON': (_) async => http.Response('<html>', 200),
      'a page without items': (_) async =>
          jsonResponse(200, {'page': 1, 'limit': 20, 'total': 0}),
      'a task without a title': (_) async => taskPageResponse([
        {'id': _groceriesId, 'status': 'open'},
      ]),
      'a task with an unknown status': (_) async => taskPageResponse([
        {..._groceries, 'status': 'archived'},
      ]),
      'a task with an invalid due date': (_) async => taskPageResponse([
        {..._groceries, 'dueDate': '2026-02-30'},
      ]),
    };
    for (final MapEntry(key: name, value: failure) in failures.entries) {
      testWidgets('AC-006: $name on the first page shows Could not load '
          'tasks and Retry', (tester) async {
        final api = FakeTaskNest()..handler = _answer(list: failure);

        await _openTasks(tester, api);

        expect(find.text('Could not load tasks'), findsOneWidget);
        expect(
          find.text('Check your connection and try again.'),
          findsOneWidget,
        );
        expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
        expect(find.byType(Checkbox), findsNothing);
        expect(find.text('Unexpected error'), findsNothing);
        expect(myTasksTitle, findsOneWidget);
      });
    }

    testWidgets('AC-006: a first page that takes over 15 seconds shows Could '
        'not load tasks', (tester) async {
      final api = FakeTaskNest()
        ..handler = _answer(list: (_) => Completer<http.Response>().future);
      await startApp(tester, buildSession(api, MemoryTokenStore(testToken)));
      expect(_loadingTasks, findsOneWidget);

      await tester.pump(const Duration(seconds: 14));
      expect(find.text('Could not load tasks'), findsNothing);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.text('Could not load tasks'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
    });

    testWidgets('AC-007: Retry shows loading again and then the tasks', (
      tester,
    ) async {
      final api = FakeTaskNest()
        ..handler = _answer(
          list: (_) async =>
              errorResponse(500, 'SERVER_ERROR', 'Unexpected error'),
        );
      await _openTasks(tester, api);
      expect(find.text('Could not load tasks'), findsOneWidget);

      final page = Completer<http.Response>();
      api.handler = _answer(list: (_) => page.future);
      await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
      await tester.pump();

      expect(find.text('Could not load tasks'), findsNothing);
      expect(_loadingTasks, findsOneWidget);

      page.complete(taskPageResponse(_mockupTasks));
      await tester.pumpAndSettle();

      expect(find.text('Buy groceries'), findsOneWidget);
      expect(api.listRequests, hasLength(2));
      expect(
        api.listRequests.last.url.toString(),
        '$testBaseUrl/tasks?page=1&limit=20',
      );
    });
  });

  group('Filters', () {
    testWidgets('AC-008: the Open filter shows only open tasks', (
      tester,
    ) async {
      final api = _apiWith(_mockupTasks);
      await _openTasks(tester, api);

      await _tapFilter(tester, 'Open');

      expect(
        api.listRequests.last.url.toString(),
        '$testBaseUrl/tasks?page=1&limit=20&status=open',
      );
      expect(find.text('Buy groceries'), findsOneWidget);
      expect(find.text('Pay electricity bill'), findsOneWidget);
      expect(find.text('Book train tickets'), findsNothing);
      expect(
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Open')),
        isNotNull,
      );
      expect(find.widgetWithText(OutlinedButton, 'All'), findsOneWidget);
    });

    testWidgets('AC-008: changing the filter shows loading until the page '
        'arrives', (tester) async {
      final api = _apiWith(_mockupTasks);
      await _openTasks(tester, api);
      final page = Completer<http.Response>();
      api.handler = _answer(list: (_) => page.future);

      await tester.tap(_filter('Open'));
      await tester.pump();

      expect(_loadingTasks, findsOneWidget);
      expect(find.text('Buy groceries'), findsNothing);

      page.complete(taskPageResponse([_groceries, _bill]));
      await tester.pumpAndSettle();
      expect(find.text('Buy groceries'), findsOneWidget);
    });

    testWidgets('AC-009: the Done filter shows only done tasks', (
      tester,
    ) async {
      final api = _apiWith(_mockupTasks);
      await _openTasks(tester, api);

      await _tapFilter(tester, 'Done');

      expect(
        api.listRequests.last.url.toString(),
        '$testBaseUrl/tasks?page=1&limit=20&status=done',
      );
      expect(find.text('Book train tickets'), findsOneWidget);
      expect(find.text('Buy groceries'), findsNothing);
      expect(find.text('Pay electricity bill'), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Done'), findsOneWidget);
    });

    testWidgets('AC-010: Open with no tasks shows No open tasks without Add '
        'task', (tester) async {
      await _openTasks(tester, _apiWith([_tickets]));

      await _tapFilter(tester, 'Open');

      expect(find.text('No open tasks'), findsOneWidget);
      expect(find.text('No tasks yet'), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Add task'), findsNothing);
      expect(_addTaskFab, findsOneWidget);
    });

    testWidgets('AC-010: Done with no tasks shows No done tasks without Add '
        'task', (tester) async {
      await _openTasks(tester, _apiWith([_groceries, _bill]));

      await _tapFilter(tester, 'Done');

      expect(find.text('No done tasks'), findsOneWidget);
      expect(find.text('No tasks yet'), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Add task'), findsNothing);
      expect(_addTaskFab, findsOneWidget);
    });

    testWidgets('AC-011: back to All lists every task', (tester) async {
      final api = _apiWith(_mockupTasks);
      await _openTasks(tester, api);
      await _tapFilter(tester, 'Done');
      expect(find.text('Buy groceries'), findsNothing);

      await _tapFilter(tester, 'All');

      expect(
        api.listRequests.last.url.toString(),
        '$testBaseUrl/tasks?page=1&limit=20',
      );
      expect(api.listRequests, hasLength(3));
      expect(find.text('Buy groceries'), findsOneWidget);
      expect(find.text('Pay electricity bill'), findsOneWidget);
      expect(find.text('Book train tickets'), findsOneWidget);
    });

    testWidgets('AC-011: tapping the selected filter sends no request', (
      tester,
    ) async {
      final api = _apiWith(_mockupTasks);
      await _openTasks(tester, api);

      await _tapFilter(tester, 'All');

      expect(api.listRequests, hasLength(1));
    });

    testWidgets('AC-011: an answer for a filter no longer selected is '
        'ignored', (tester) async {
      final api = _apiWith(_mockupTasks);
      await _openTasks(tester, api);
      final slowDone = Completer<http.Response>();
      api.handler = _answer(
        list: (request) => request.url.queryParameters['status'] == 'done'
            ? slowDone.future
            : _serve(_mockupTasks)(request),
      );

      await tester.tap(_filter('Done'));
      await tester.pump();
      await _tapFilter(tester, 'All');
      slowDone.complete(taskPageResponse([_tickets]));
      await tester.pumpAndSettle();

      expect(find.text('Buy groceries'), findsOneWidget);
      expect(find.text('Book train tickets'), findsOneWidget);
    });
  });

  group('Marking done and reopening', () {
    testWidgets('AC-012: ticking an open task marks it done at once and sends '
        'one update', (tester) async {
      final answer = Completer<http.Response>();
      final api = FakeTaskNest()
        ..handler = _answer(
          list: _serve(_mockupTasks),
          update: (_) => answer.future,
        );
      await _openTasks(tester, api);

      await tester.tap(_checkboxOf('Buy groceries'));
      await tester.pump();

      expect(_ticked(tester, 'Buy groceries'), isTrue);
      final request = api.updateRequests.single;
      expect(request.url.toString(), '$testBaseUrl/tasks/$_groceriesId');
      expect(jsonDecode(request.body), {'status': 'done'});
      expect(request.headers['authorization'], 'Bearer $testToken');
      expect(request.headers['content-type'], startsWith('application/json'));

      await tester.tap(_checkboxOf('Buy groceries'));
      await tester.pump();
      expect(api.updateRequests, hasLength(1));

      answer.complete(_updated(_groceries, 'done'));
      await tester.pumpAndSettle();

      expect(_ticked(tester, 'Buy groceries'), isTrue);
      expect(find.text('Could not update task'), findsNothing);
    });

    testWidgets('AC-013: clearing a done task reopens it at once and sends '
        'one update', (tester) async {
      final answer = Completer<http.Response>();
      final api = FakeTaskNest()
        ..handler = _answer(
          list: _serve(_mockupTasks),
          update: (_) => answer.future,
        );
      await _openTasks(tester, api);

      await tester.tap(_checkboxOf('Book train tickets'));
      await tester.pump();

      expect(_ticked(tester, 'Book train tickets'), isFalse);
      final request = api.updateRequests.single;
      expect(request.url.toString(), '$testBaseUrl/tasks/$_ticketsId');
      expect(_statusSent(request), 'open');

      answer.complete(_updated(_tickets, 'open'));
      await tester.pumpAndSettle();

      expect(_ticked(tester, 'Book train tickets'), isFalse);
      expect(api.updateRequests, hasLength(1));
    });

    testWidgets('AC-013: the updated task returned by the API replaces the '
        'row', (tester) async {
      final api = FakeTaskNest()
        ..handler = _answer(
          list: _serve(_mockupTasks),
          update: (_) async => jsonResponse(200, {
            ..._groceries,
            'title': 'Buy groceries and milk',
            'status': 'done',
          }),
        );
      await _openTasks(tester, api);

      await tester.tap(_checkboxOf('Buy groceries'));
      await tester.pumpAndSettle();

      expect(find.text('Buy groceries and milk'), findsOneWidget);
      expect(_ticked(tester, 'Buy groceries and milk'), isTrue);
    });

    final failures = <String, Future<http.Response> Function(http.Request)>{
      '400': (_) async =>
          errorResponse(400, 'VALIDATION_ERROR', 'Invalid status'),
      '404': (_) async => errorResponse(404, 'NOT_FOUND', 'Task not found'),
      '500': (_) async =>
          errorResponse(500, 'SERVER_ERROR', 'Unexpected error'),
      'no connection': (request) async =>
          throw http.ClientException('Connection refused', request.url),
      'a body that is not a Task': (_) async => jsonResponse(200, {'ok': true}),
    };
    for (final MapEntry(key: name, value: failure) in failures.entries) {
      testWidgets('AC-014: an update that fails with $name reverts the '
          'checkbox and shows Could not update task', (tester) async {
        final api = FakeTaskNest()
          ..handler = _answer(list: _serve(_mockupTasks), update: failure);
        await _openTasks(tester, api);

        await tester.tap(_checkboxOf('Buy groceries'));
        await tester.pumpAndSettle();

        expect(_ticked(tester, 'Buy groceries'), isFalse);
        expect(find.text('Could not update task'), findsOneWidget);
        expect(find.text('Task not found'), findsNothing);
        expect(myTasksTitle, findsOneWidget);
      });
    }

    testWidgets('AC-014: a reopen that times out ticks the checkbox again', (
      tester,
    ) async {
      final api = FakeTaskNest()
        ..handler = _answer(
          list: _serve(_mockupTasks),
          update: (_) => Completer<http.Response>().future,
        );
      await _openTasks(tester, api);

      await tester.tap(_checkboxOf('Book train tickets'));
      await tester.pump();
      expect(_ticked(tester, 'Book train tickets'), isFalse);

      await tester.pump(const Duration(seconds: 16));
      await tester.pumpAndSettle();

      expect(_ticked(tester, 'Book train tickets'), isTrue);
      expect(find.text('Could not update task'), findsOneWidget);
    });

    testWidgets('AC-015: under Open a task marked done leaves the list', (
      tester,
    ) async {
      final api = FakeTaskNest()
        ..handler = _answer(
          list: _serve(_mockupTasks),
          update: (_) async => _updated(_groceries, 'done'),
        );
      await _openTasks(tester, api);
      await _tapFilter(tester, 'Open');

      await tester.tap(_checkboxOf('Buy groceries'));
      await tester.pumpAndSettle();

      expect(find.text('Buy groceries'), findsNothing);
      expect(find.text('Pay electricity bill'), findsOneWidget);
    });

    testWidgets('AC-015: under Done a reopened task leaves the list', (
      tester,
    ) async {
      final api = FakeTaskNest()
        ..handler = _answer(
          list: _serve(_mockupTasks),
          update: (_) async => _updated(_tickets, 'open'),
        );
      await _openTasks(tester, api);
      await _tapFilter(tester, 'Done');

      await tester.tap(_checkboxOf('Book train tickets'));
      await tester.pumpAndSettle();

      expect(find.text('Book train tickets'), findsNothing);
      expect(find.text('No done tasks'), findsOneWidget);
    });

    testWidgets('AC-015: under Open a failed update keeps the task listed', (
      tester,
    ) async {
      final api = FakeTaskNest()
        ..handler = _answer(
          list: _serve(_mockupTasks),
          update: (_) async =>
              errorResponse(500, 'SERVER_ERROR', 'Unexpected error'),
        );
      await _openTasks(tester, api);
      await _tapFilter(tester, 'Open');

      await tester.tap(_checkboxOf('Buy groceries'));
      await tester.pumpAndSettle();

      expect(find.text('Buy groceries'), findsOneWidget);
      expect(_ticked(tester, 'Buy groceries'), isFalse);
    });
  });

  group('Paging', () {
    testWidgets('AC-016: 45 tasks load 20 at a time as the user scrolls to '
        'the end', (tester) async {
      final all = _numberedTasks(45);
      final serve = _serve(all);
      Completer<void>? hold;
      final api = FakeTaskNest()
        ..handler = _answer(
          list: (request) async {
            final gate = hold;
            if (gate != null) await gate.future;
            return serve(request);
          },
        );
      await _openTasks(tester, api);
      expect(api.listRequests, hasLength(1));
      expect(find.text('Task 1'), findsOneWidget);

      hold = Completer<void>();
      await _scrollToEnd(tester);

      expect(api.listRequests, hasLength(2));
      expect(api.listRequests[1].url.queryParameters, {
        'page': '2',
        'limit': '20',
      });
      expect(find.text('Loading more...'), findsOneWidget);

      hold.complete();
      hold = null;
      await tester.pumpAndSettle();
      expect(find.text('Loading more...'), findsNothing);

      await _scrollToEnd(tester);
      await tester.pumpAndSettle();

      expect(api.listRequests, hasLength(3));
      expect(api.listRequests[2].url.queryParameters['page'], '3');

      await _scrollToEnd(tester);
      await tester.pumpAndSettle();
      expect(find.text('Task 45'), findsOneWidget);

      await _scrollToEnd(tester);
      await tester.pumpAndSettle();

      expect(api.listRequests, hasLength(3));
      expect(find.text('Loading more...'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Task 1'),
        -500,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Task 1'), findsOneWidget);
    });

    testWidgets('AC-016: an empty next page stops paging', (tester) async {
      final api = FakeTaskNest()
        ..handler = _answer(
          list: (request) async => request.url.queryParameters['page'] == '1'
              ? taskPageResponse(_numberedTasks(20), total: 45)
              : taskPageResponse(const [], page: 2, total: 45),
        );
      await _openTasks(tester, api);

      await _scrollToEnd(tester);
      await tester.pumpAndSettle();
      await _scrollToEnd(tester);
      await tester.pumpAndSettle();

      expect(api.listRequests, hasLength(2));
    });

    testWidgets('AC-016: the Open filter pages with its status', (
      tester,
    ) async {
      final api = _apiWith(_numberedTasks(30));
      await _openTasks(tester, api);
      await _tapFilter(tester, 'Open');

      await _scrollToEnd(tester);
      await tester.pumpAndSettle();

      expect(api.listRequests.last.url.queryParameters, {
        'page': '2',
        'limit': '20',
        'status': 'open',
      });
      await _scrollToEnd(tester);
      await tester.pumpAndSettle();
      expect(find.text('Task 30'), findsOneWidget);
    });

    testWidgets('AC-017: a failed next page keeps the rows, shows Could not '
        'load more tasks, and retries the same page', (tester) async {
      final serve = _serve(_numberedTasks(45));
      var failNext = true;
      final api = FakeTaskNest()
        ..handler = _answer(
          list: (request) async {
            if (request.url.queryParameters['page'] == '2' && failNext) {
              failNext = false;
              return errorResponse(500, 'SERVER_ERROR', 'Unexpected error');
            }
            return serve(request);
          },
        );
      await _openTasks(tester, api);

      await _scrollToEnd(tester);
      await tester.pumpAndSettle();

      expect(find.text('Could not load more tasks'), findsOneWidget);
      expect(find.text('Task 20'), findsOneWidget);
      expect(find.text('Loading more...'), findsNothing);
      expect(find.text('Could not load tasks'), findsNothing);

      await _scrollToEnd(tester);
      await tester.pumpAndSettle();

      expect(api.listRequests, hasLength(3));
      expect(api.listRequests[1].url.queryParameters['page'], '2');
      expect(api.listRequests[2].url.queryParameters['page'], '2');
      await _scrollToEnd(tester);
      await tester.pumpAndSettle();
      expect(find.text('Task 40'), findsOneWidget);
    });
  });

  group('Pull to refresh', () {
    testWidgets('AC-018: pulling down reloads the first page with the '
        'selected filter', (tester) async {
      final api = _apiWith(_mockupTasks);
      await _openTasks(tester, api);
      await _tapFilter(tester, 'Open');
      api.handler = _answer(
        list: (_) async => taskPageResponse([
          taskJson(id: _billId, title: 'Pay water bill', dueDate: '2027-01-09'),
        ]),
      );

      await _pullToRefresh(tester);

      expect(
        api.listRequests.last.url.toString(),
        '$testBaseUrl/tasks?page=1&limit=20&status=open',
      );
      expect(find.text('Pay water bill'), findsOneWidget);
      expect(find.text('Due 9 Jan 2027'), findsOneWidget);
      expect(find.text('Buy groceries'), findsNothing);
    });

    testWidgets('AC-018: pulling down on the empty state loads new tasks', (
      tester,
    ) async {
      final api = _apiWith(const []);
      await _openTasks(tester, api);
      api.handler = _answer(list: _serve(_mockupTasks));

      await _pullToRefresh(tester);

      expect(find.text('No tasks yet'), findsNothing);
      expect(find.text('Buy groceries'), findsOneWidget);
    });

    testWidgets('AC-019: a failed refresh keeps the rows and shows Could not '
        'load tasks', (tester) async {
      final api = _apiWith(_mockupTasks);
      await _openTasks(tester, api);
      api.handler = _answer(
        list: (request) async =>
            throw http.ClientException('Connection refused', request.url),
      );

      await _pullToRefresh(tester);

      expect(api.listRequests, hasLength(2));
      expect(find.text('Buy groceries'), findsOneWidget);
      expect(find.text('Book train tickets'), findsOneWidget);
      expect(find.text('Could not load tasks'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Retry'), findsNothing);
    });
  });

  group('Session expired', () {
    final unauthorized = errorResponse(
      401,
      'UNAUTHORIZED',
      'Missing or expired token',
    );

    testWidgets('AC-020: a 401 on loading tasks opens Login with Session '
        'expired, and a restart opens Login', (tester) async {
      final api = FakeTaskNest()
        ..handler = _answer(list: (_) async => unauthorized);
      final store = await _openTasks(tester, api);

      expect(signInButton, findsOneWidget);
      expect(myTasksTitle, findsNothing);
      expect(find.text('Session expired'), findsOneWidget);
      expect(find.text('Could not load tasks'), findsNothing);

      await restartApp(tester, api, store);

      expect(store.token, isNull);
      expect(signInButton, findsOneWidget);
    });

    testWidgets('AC-020: a 401 on updating a task opens Login with Session '
        'expired, and a restart opens Login', (tester) async {
      final api = FakeTaskNest()
        ..handler = _answer(
          list: _serve(_mockupTasks),
          update: (_) async => unauthorized,
        );
      final store = await _openTasks(tester, api);

      await tester.tap(_checkboxOf('Buy groceries'));
      await tester.pumpAndSettle();

      expect(signInButton, findsOneWidget);
      expect(myTasksTitle, findsNothing);
      expect(find.text('Session expired'), findsOneWidget);
      expect(find.text('Could not update task'), findsNothing);

      await restartApp(tester, api, store);

      expect(store.token, isNull);
      expect(signInButton, findsOneWidget);
    });

    testWidgets('AC-020: a 401 on refresh opens Login with Session expired', (
      tester,
    ) async {
      final api = _apiWith(_mockupTasks);
      await _openTasks(tester, api);
      api.handler = _answer(list: (_) async => unauthorized);

      await _pullToRefresh(tester);

      expect(signInButton, findsOneWidget);
      expect(find.text('Session expired'), findsOneWidget);
      expect(find.text('Could not load tasks'), findsNothing);
    });
  });

  group('Non-functional', () {
    testWidgets('AC-021: every tappable control on My tasks is at least '
        '48 dp', (tester) async {
      final api = _apiWith(_mockupTasks);
      await _openTasks(tester, api);

      _expectAtLeast48(tester, _filter('All'));
      _expectAtLeast48(tester, _filter('Open'));
      _expectAtLeast48(tester, _filter('Done'));
      _expectAtLeast48(tester, find.byType(Checkbox));
      _expectAtLeast48(tester, _addTaskFab);

      api.handler = _answer(list: _serve(const []));
      await _pullToRefresh(tester);
      _expectAtLeast48(tester, find.widgetWithText(FilledButton, 'Add task'));

      api.handler = _answer(
        list: (_) async =>
            errorResponse(500, 'SERVER_ERROR', 'Unexpected error'),
      );
      await _tapFilter(tester, 'Done');
      _expectAtLeast48(tester, find.widgetWithText(FilledButton, 'Retry'));
    });

    for (final state in ['list', 'empty state', 'load error']) {
      testWidgets('AC-022: the $state follows a 200% system text size '
          'without overflow', (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final api = FakeTaskNest()
          ..handler = _answer(
            list: switch (state) {
              'list' => _serve(_mockupTasks),
              'empty state' => _serve(const []),
              _ => (_) async => errorResponse(
                500,
                'SERVER_ERROR',
                'Unexpected error',
              ),
            },
          );
        await _openTasks(tester, api);
        final probe = find.text('All');
        final normalHeight = tester.getSize(probe).height;

        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpAndSettle();

        expect(tester.getSize(probe).height, greaterThan(normalHeight * 1.5));
        expect(tester.takeException(), isNull);

        final control = switch (state) {
          'list' => _checkboxOf('Book train tickets'),
          'empty state' => find.widgetWithText(FilledButton, 'Add task'),
          _ => find.widgetWithText(FilledButton, 'Retry'),
        };
        await tester.scrollUntilVisible(
          control,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        final requestsBefore = api.requests.length;
        await tester.tap(control);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        switch (state) {
          case 'list':
            expect(api.updateRequests, hasLength(1));
          case 'empty state':
            expect(
              find.text('Adding tasks is not available yet.'),
              findsOneWidget,
            );
          default:
            expect(api.requests.length, requestsBefore + 1);
        }
        await tester.drag(_taskList, const Offset(0, 20000));
        await tester.pumpAndSettle();
        await tester.tap(_filter('Done'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('AC-023: loading, updating and refreshing tasks never log the '
        'token', (tester) async {
      final logged = <String>[];
      final originalDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) logged.add(message);
      };
      addTearDown(() => debugPrint = originalDebugPrint);

      final api = FakeTaskNest()
        ..handler = _answer(
          list: _serve(_mockupTasks),
          update: (_) async => _updated(_groceries, 'done'),
        );
      await _openTasks(tester, api);
      await tester.tap(_checkboxOf('Buy groceries'));
      await tester.pumpAndSettle();
      await _pullToRefresh(tester);

      expect(api.listRequests, hasLength(2));
      expect(api.updateRequests, hasLength(1));
      expect(
        api.requests.every(
          (r) => r.headers['authorization'] == 'Bearer $testToken',
        ),
        isTrue,
      );
      expect(logged.join('\n'), isNot(contains(testToken)));
    });
  });
}
