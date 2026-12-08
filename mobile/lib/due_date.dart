/// A calendar date as the API sends it (`2026-12-05`), with no time zone.
class DueDate {
  const DueDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  static final RegExp _format = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  static const List<String> _months = [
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
  ];

  /// The date [value] names, or `null` when it is not a real `yyyy-MM-dd` date (`2026-02-30` is not).
  static DueDate? tryParse(String value) {
    final match = _format.firstMatch(value);
    if (match == null) return null;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final check = DateTime.utc(year, month, day);
    if (check.year != year || check.month != month || check.day != day) {
      return null;
    }
    return DueDate(year, month, day);
  }

  /// `5 Dec 2026`.
  String get label => '$day ${_months[month - 1]} $year';
}

/// The row's due-date line: `Due 5 Dec 2026`, or `No due date`.
String dueDateLine(DueDate? date) =>
    date == null ? 'No due date' : 'Due ${date.label}';
