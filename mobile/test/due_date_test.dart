import 'package:flutter_test/flutter_test.dart';
import 'package:hello_scaffold/due_date.dart';

void main() {
  group('DueDate.tryParse', () {
    test('reads a yyyy-MM-dd date', () {
      final date = DueDate.tryParse('2026-12-05')!;
      expect([date.year, date.month, date.day], [2026, 12, 5]);
    });

    test('accepts 29 February in a leap year', () {
      expect(DueDate.tryParse('2028-02-29'), isNotNull);
    });

    for (final value in [
      '',
      '2026-02-30',
      '2027-02-29',
      '2026-13-01',
      '2026-00-10',
      '2026-1-5',
      '05-12-2026',
      '2026-12-05T10:00:00Z',
    ]) {
      test('refuses "$value"', () => expect(DueDate.tryParse(value), isNull));
    }
  });

  group('dueDateLine', () {
    test('shows Due d MMM yyyy without a leading zero', () {
      expect(dueDateLine(DueDate.tryParse('2026-12-05')), 'Due 5 Dec 2026');
    });

    test('names every month', () {
      final months = [
        for (var m = 1; m <= 12; m++)
          dueDateLine(DueDate(2026, m, 30)).split(' ')[2],
      ];
      expect(months, [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ]);
    });

    test('shows No due date when there is none', () {
      expect(dueDateLine(null), 'No due date');
    });
  });
}
