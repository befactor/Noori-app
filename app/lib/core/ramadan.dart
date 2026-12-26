import 'store.dart';

/// Expected first day of Ramadan and its length (the same table as the web app; a parent can move it by a day).
const _table = [
  ('2026-02-18', 30),
  ('2027-02-08', 29),
  ('2028-01-28', 29),
  ('2029-01-16', 29),
  ('2030-01-05', 30),
  ('2030-12-26', 29),
  ('2031-12-16', 29),
  ('2032-12-04', 30),
  ('2033-11-23', 30),
  ('2034-11-12', 30),
  ('2035-11-01', 30),
  ('2036-10-21', 29),
];

enum Season { before, fasting, eid, unknown }

/// Where [today] stands: days left before Ramadan, the day of the month, or Eid.
class Ramadan {
  Ramadan._(this.season, this.key, this.first, this.length, this.n, this.left);
  final Season season;

  /// The year's own name in the table, for what a parent changed.
  final String key;
  final DateTime first;

  /// 29 or 30; [n] is the day of Ramadan or of Eid, [left] the days until the next thing.
  final int length, n, left;

  /// The date of day [i], counted from 0.
  String day(int i) => AppStore.dayKey(DateTime.utc(first.year, first.month, first.day + i));

  static DateTime _utc(String s) => DateTime.utc(int.parse(s.substring(0, 4)), int.parse(s.substring(5, 7)), int.parse(s.substring(8, 10)));

  static Ramadan of(String today, {int Function(String key, String what)? moved}) {
    final n = _utc(today);
    for (final (k, len) in _table) {
      final a = _utc(k).add(Duration(days: moved?.call(k, 's') ?? 0)), m = (len + (moved?.call(k, 'l') ?? 0)).clamp(29, 30), e = a.add(Duration(days: m));
      if (n.isBefore(a)) return Ramadan._(Season.before, k, a, m, 0, a.difference(n).inDays);
      if (n.isBefore(e)) return Ramadan._(Season.fasting, k, a, m, n.difference(a).inDays + 1, e.difference(n).inDays);
      if (n.isBefore(e.add(const Duration(days: 3)))) return Ramadan._(Season.eid, k, a, m, n.difference(e).inDays + 1, 0);
    }
    return Ramadan._(Season.unknown, '', n, 30, 0, 0);
  }
}
