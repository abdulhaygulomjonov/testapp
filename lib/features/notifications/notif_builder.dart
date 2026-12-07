/// Eski `nBuild()` (block-01.js) ning Dart varianti.
/// Natija: Android `notifSync` kutadigan ro'yxat —
/// `{id, ts (ms), ch, title, body}`.
///
/// Hozircha qamrab olingan manbalar: muhim sanalar va vazifalar.
/// Hali ulanmagan: kun bloklari, 40 kun, namoz eslatmalari, maxsus
/// eslatmalar (memos), Sunnat, kun jadvali (qarang GAP_ANALYSIS B5/B8).
class NotifEntry {
  final String id;
  final int ts;
  final String ch;
  final String title;
  final String body;
  const NotifEntry({
    required this.id,
    required this.ts,
    required this.ch,
    required this.title,
    required this.body,
  });

  Map<String, dynamic> toJson() =>
      {'id': id, 'ts': ts, 'ch': ch, 'title': title, 'body': body};
}

class DateSource {
  final int id;
  final String title;
  final String dateIso; // yyyy-MM-dd
  final int? remindDays;
  final String? remindTime; // HH:mm
  const DateSource(this.id, this.title, this.dateIso, this.remindDays, this.remindTime);
}

class TaskSource {
  final int id;
  final String title;
  final bool done;
  final DateTime? start;
  final DateTime? end;
  final int? leadMin; // vazifaga necha daqiqa qolganda (i.n)
  const TaskSource(this.id, this.title, this.done, this.start, this.end, this.leadMin);
}

String _lead(int m) {
  if (m >= 1440) return '1 kun';
  if (m >= 60) return '${m ~/ 60} soat';
  return '$m daqiqa';
}

String _two(int n) => n.toString().padLeft(2, '0');

String _fmtDate(DateTime d) => '${_two(d.day)}.${_two(d.month)}.${d.year}';
String _fmtDT(DateTime d) => '${_fmtDate(d)} ${_two(d.hour)}:${_two(d.minute)}';

DateTime? _parseIso(String s) {
  final p = s.split('-');
  if (p.length != 3) return null;
  final y = int.tryParse(p[0]), m = int.tryParse(p[1]), d = int.tryParse(p[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}

List<NotifEntry> buildNotifications({
  required bool on,
  required bool datesOn,
  required bool taskStartOn,
  required bool taskEndOn,
  required int leadMin,
  required List<DateSource> dates,
  required List<TaskSource> tasks,
  DateTime? nowOverride,
}) {
  if (!on) return const [];
  final now = nowOverride ?? DateTime.now();
  final nowMs = now.millisecondsSinceEpoch;
  final horizon = nowMs + const Duration(days: 60).inMilliseconds;
  final out = <NotifEntry>[];

  bool inRange(int t) => t > nowMs && t < horizon;

  if (datesOn) {
    for (final it in dates) {
      final r = it.remindDays;
      if (r == null) continue;
      final d = _parseIso(it.dateIso);
      if (d == null) continue;
      final hm = (it.remindTime ?? '09:00').split(':');
      final h = int.tryParse(hm[0]) ?? 9;
      final mi = hm.length > 1 ? (int.tryParse(hm[1]) ?? 0) : 0;
      final t = DateTime(d.year, d.month, d.day - r, h, mi).millisecondsSinceEpoch;
      if (!inRange(t)) continue;
      out.add(NotifEntry(
        id: 'd${it.id}',
        ts: t,
        ch: 'dates',
        title: it.title,
        body: '${r == 0 ? 'Bugun! ' : '$r kun qoldi · '}${_fmtDate(d)}',
      ));
    }
  }

  for (final tk in tasks) {
    if (tk.done) continue;
    final n = tk.leadMin;
    final base = tk.start ?? tk.end;
    if (n != null && base != null) {
      final t = base.millisecondsSinceEpoch - n * 60000;
      if (inRange(t)) {
        out.add(NotifEntry(
          id: 'tn${tk.id}',
          ts: t,
          ch: 'tasks',
          title: tk.title,
          body: '${n > 0 ? 'Vazifaga ${_lead(n)} qoldi · ' : 'Vazifa vaqti keldi · '}${_fmtDT(base)}',
        ));
      }
      continue;
    }
    if (taskStartOn && tk.start != null) {
      final t = tk.start!.millisecondsSinceEpoch;
      if (inRange(t)) {
        out.add(NotifEntry(
          id: 'ts${tk.id}',
          ts: t,
          ch: 'tasks',
          title: tk.title,
          body: 'Vazifa boshlanish vaqti: ${_fmtDT(tk.start!)}',
        ));
      }
    }
    if (taskEndOn && tk.end != null) {
      final t = tk.end!.millisecondsSinceEpoch - leadMin * 60000;
      if (inRange(t)) {
        out.add(NotifEntry(
          id: 'te${tk.id}',
          ts: t,
          ch: 'tasks',
          title: tk.title,
          body: '${leadMin > 0 ? 'Tugashiga ${_lead(leadMin)} qoldi · ' : 'Tugash vaqti · '}${_fmtDT(tk.end!)}',
        ));
      }
    }
  }

  out.sort((a, b) => a.ts.compareTo(b.ts));
  return out.length > 4000 ? out.sublist(0, 4000) : out;
}
