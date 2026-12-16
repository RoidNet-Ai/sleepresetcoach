import 'facts.dart';
import 'lessons.dart';

/// Numbers that appear in copy, taken from the data itself. Anything a person
/// can read as a count comes from here, so it cannot drift from the lessons.
final Map<String, String> copyCounts = {
  'n': '$lessonCount',
  's': '${stages.length}',
  'f': '${facts.length}',
};
