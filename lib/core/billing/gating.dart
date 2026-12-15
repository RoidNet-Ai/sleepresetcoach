/// Free-tier rule (Muhammad, 2026-12-12, generalised to all apps):
/// 35% of a programme's steps are open, rounded up. A rewarded ad opens one
/// more step; Pro opens everything.
///
/// 21 lessons -> 8 free, 12 -> 5 free, 30 -> 11 free.
int freeStepsFor(int total) {
  if (total <= 0) return 0;
  final free = (total * 35 / 100).ceil();
  return free > total ? total : free;
}

/// How many leading lessons are open for this user.
int unlockedLessonsFor(
  int total, {
  required bool pro,
  required int rewardedExtra,
}) {
  if (pro) return total;
  final open = freeStepsFor(total) + rewardedExtra;
  return open > total ? total : open;
}

/// The single gate every entry point reads. Fail-closed: [pro] comes from the
/// cached/verified entitlement only, so a RevenueCat failure or a missing key
/// keeps paid lessons locked.
bool isLessonUnlocked(
  int index,
  int total, {
  required bool pro,
  required int rewardedExtra,
}) =>
    index < unlockedLessonsFor(total, pro: pro, rewardedExtra: rewardedExtra);
