const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Today, 14:05", "Yesterday, 09:30", "3 Mar" or "3 Mar 2024".
String formatNoteDate(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  bool isDay(DateTime day) =>
      date.year == day.year && date.month == day.month && date.day == day.day;
  String two(int number) => number.toString().padLeft(2, '0');

  final time = '${two(date.hour)}:${two(date.minute)}';
  if (isDay(today)) return 'Today, $time';
  if (isDay(DateTime(today.year, today.month, today.day - 1))) {
    return 'Yesterday, $time';
  }
  final day = '${date.day} ${_months[date.month - 1]}';
  return date.year == today.year ? day : '$day ${date.year}';
}
