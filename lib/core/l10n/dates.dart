/// Dates the way a person says them. The diary stores a plain yyyy-MM-dd, and
/// that string is what gets written to disk; it is never what a user reads.
library;

import '../models/sleep.dart';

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

/// "11:05 PM" in English, "11:05 م" in Arabic. The diary stores "HH:mm" and
/// that is what is written to disk; a person reads a twelve-hour clock, and the
/// app sells in the United States. An unparseable value is returned unchanged.
String clockLabel(String hhmm, {required bool arabic}) {
  final minutes = clockToMinutes(hhmm);
  if (minutes == null) return hhmm;
  final h24 = minutes ~/ 60;
  final mm = (minutes % 60).toString().padLeft(2, '0');
  final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
  final suffix = h24 < 12 ? (arabic ? 'ص' : 'AM') : (arabic ? 'م' : 'PM');
  return '$h12:$mm $suffix';
}
