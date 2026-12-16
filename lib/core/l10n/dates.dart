/// Dates the way a person says them. The diary stores a plain yyyy-MM-dd, and
/// that string is what gets written to disk; it is never what a user reads.
library;

const List<String> _weekdaysEn = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthsEn = [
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

const List<String> _weekdaysAr = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> _monthsAr = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

/// "Tue 15 Dec" in English, "الثلاثاء 15 ديسمبر" in Arabic. A stored date that
/// cannot be parsed is returned unchanged, so a bad row never crashes a list.
String shortDate(String iso, {required bool arabic}) {
  final date = DateTime.tryParse(iso);
  if (date == null) return iso;
  final weekday = (arabic ? _weekdaysAr : _weekdaysEn)[date.weekday - 1];
  final month = (arabic ? _monthsAr : _monthsEn)[date.month - 1];
  return '$weekday ${date.day} $month';
}
