import 'dart:math';
import '../../models/schedule.dart';

// Default location: Riyadh, Saudi Arabia (24.7°N 46.7°E, UTC+3).
// These are used for sunrise/sunset calculations only.
const _defLat = 24.7;
const _defLon = 46.7;
const _defUtc = 3;

/// Pure-static helpers for schedule timing calculations.
/// No Riverpod, no circular imports — safe to import anywhere.
class SchedulerService {
  SchedulerService._();

  // ─── Public API ──────────────────────────────────────────────────

  /// Compute the first nextRun for a newly created / re-enabled schedule.
  static DateTime computeNextRun(Schedule s) {
    final now = DateTime.now();
    switch (s.repeat) {
      case 0: // once
        final date = s.oneTimeDate ?? now;
        final mins = _resolvedMinutes(s, date);
        return DateTime(date.year, date.month, date.day, mins ~/ 60, mins % 60);
      case 1: // daily
        return nextDailyRun(s);
      case 2: // weekly
        return nextWeeklyRun(s);
      case 3: // countdown
        return now.add(Duration(minutes: s.countdownMinutes ?? 30));
      default:
        return now;
    }
  }

  static DateTime nextDailyRun(Schedule s, {DateTime? after}) {
    final base = after ?? DateTime.now();
    final mins = _resolvedMinutes(s, base);
    final todayTarget = DateTime(base.year, base.month, base.day, mins ~/ 60, mins % 60);
    if (todayTarget.isAfter(base)) return todayTarget;
    // Try tomorrow (sun times differ day-to-day)
    final tomorrow = base.add(const Duration(days: 1));
    final tmrMins = _resolvedMinutes(s, tomorrow);
    return DateTime(tomorrow.year, tomorrow.month, tomorrow.day, tmrMins ~/ 60, tmrMins % 60);
  }

  static DateTime nextWeeklyRun(Schedule s, {DateTime? after}) {
    final base = after ?? DateTime.now();
    if (s.weekdays.isEmpty) return nextDailyRun(s, after: base);
    for (int offset = 0; offset < 8; offset++) {
      final candidate = base.add(Duration(days: offset));
      if (s.weekdays.contains(candidate.weekday)) {
        final mins = _resolvedMinutes(s, candidate);
        final t = DateTime(candidate.year, candidate.month, candidate.day, mins ~/ 60, mins % 60);
        if (t.isAfter(base)) return t;
      }
    }
    return nextDailyRun(s, after: base);
  }

  // ─── Sunrise / Sunset (approximate, lat/lon configurable) ────────

  static ({int sunrise, int sunset}) sunTimes(
    DateTime date, {
    double lat = _defLat,
    double lon = _defLon,
    int utcOffset = _defUtc,
  }) {
    final doy = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    final decl = -23.45 * _cosDeg(360.0 / 365.0 * (doy + 10));
    final cosH = -_tanDeg(lat) * _tanDeg(decl);
    final ha = _acosDegClamped(cosH); // hour angle in degrees
    // Local solar noon (civil, not mean)
    final solarNoon = 12.0 + (utcOffset - lon / 15.0);
    final srLocal = solarNoon - ha / 15.0;
    final ssLocal = solarNoon + ha / 15.0;
    return (
      sunrise: (srLocal * 60).round().clamp(0, 1439),
      sunset: (ssLocal * 60).round().clamp(0, 1439),
    );
  }

  // ─── Private helpers ─────────────────────────────────────────────

  static int _resolvedMinutes(Schedule s, DateTime date) {
    if (s.sunTrigger == 0) return s.timeMinutes ?? (7 * 60);
    final sun = sunTimes(date);
    final base = s.sunTrigger == 1 ? sun.sunrise : sun.sunset;
    return (base + (s.sunOffsetMinutes ?? 0)).clamp(0, 1439);
  }

  static double _cosDeg(double d) => cos(d * pi / 180.0);
  static double _tanDeg(double d) => tan(d * pi / 180.0);
  static double _acosDegClamped(double x) =>
      acos(x.clamp(-1.0, 1.0)) * 180.0 / pi;
}
