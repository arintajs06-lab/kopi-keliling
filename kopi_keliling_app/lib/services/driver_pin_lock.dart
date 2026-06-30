import 'package:kopi_keliling_app/constants.dart';

class DriverPinLock {
  int failedAttempts = 0;
  DateTime? lockedUntil;

  bool get isLocked =>
      lockedUntil != null && DateTime.now().isBefore(lockedUntil!);

  Duration? get remainingLock {
    if (!isLocked || lockedUntil == null) return null;
    return lockedUntil!.difference(DateTime.now());
  }

  void recordFailure() {
    failedAttempts++;
    if (failedAttempts >= kMaxPinAttempts) {
      lockedUntil = DateTime.now().add(
        const Duration(minutes: kPinLockMinutes),
      );
      failedAttempts = 0;
    }
  }

  void reset() {
    failedAttempts = 0;
    lockedUntil = null;
  }
}

class DriverPinLockRegistry {
  final Map<String, DriverPinLock> _locks = {};

  DriverPinLock of(String driverId) =>
      _locks.putIfAbsent(driverId, DriverPinLock.new);

  void clear(String driverId) => _locks.remove(driverId);

  void clearAll() => _locks.clear();
}
