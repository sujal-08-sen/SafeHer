/// Small hand written date helpers, so the app does not need the intl
/// package for three formats.
class DateLabels {
  const DateLabels._();

  static const List<String> _months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String _two(int value) => value.toString().padLeft(2, '0');

  static String _hour12(DateTime time) {
    final int hour = time.hour % 12;
    return _two(hour == 0 ? 12 : hour);
  }

  static String _period(DateTime time) => time.hour < 12 ? 'AM' : 'PM';

  /// 06:12 PM
  static String clock(DateTime time) =>
      '${_hour12(time)}:${_two(time.minute)} ${_period(time)}';

  /// 06:12:45 PM
  static String clockWithSeconds(DateTime time) =>
      '${_hour12(time)}:${_two(time.minute)}:${_two(time.second)} '
      '${_period(time)}';

  /// 04 Dec 2026, 06:12 PM
  static String dateTime(DateTime time) =>
      '${_two(time.day)} ${_months[time.month - 1]} ${time.year}, '
      '${clock(time)}';

  /// 20261204_181245 - safe inside a file name.
  static String fileStamp(DateTime time) =>
      '${time.year}${_two(time.month)}${_two(time.day)}_'
      '${_two(time.hour)}${_two(time.minute)}${_two(time.second)}';
}
