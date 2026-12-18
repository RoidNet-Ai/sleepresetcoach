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
  if (total <= 0) return 0;
  if (pro) return total;
  // A negative or corrupt rewarded count must never shrink the free tier,
  // and earned lessons can never open more than the whole programme.
  final extra = rewardedExtra < 0 ? 0 : rewardedExtra;
  final open = freeStepsFor(total) + extra;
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
    index >= 0 &&
    index < unlockedLessonsFor(total, pro: pro, rewardedExtra: rewardedExtra);
