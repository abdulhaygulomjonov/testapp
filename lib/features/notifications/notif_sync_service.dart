import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/native_bridge/native_channel.dart';
import '../../core/storage/app_db.dart';
import '../tasks/tasks_screen.dart';
import 'notif_builder.dart';
import 'notif_settings.dart';

/// Eski `nSchedule()/nSend()/liveSend()` — o'zgarishdan 900 ms keyin
/// ro'yxatni qayta tuzib, Android `notifSync` ga yuboradi.
class NotifSyncService {
  final Ref _ref;
  Timer? _t;
  int lastCount = 0;

  NotifSyncService(this._ref);

  void schedule() {
    _t?.cancel();
    _t = Timer(const Duration(milliseconds: 900), () {
      _t = null;
      send();
    });
  }

  /// Kutayotgan yuborishni darhol bajaradi (ilova fonga ketayotganda).
  Future<void> flush() async {
    if (_t != null) {
      _t!.cancel();
      _t = null;
      await send();
    }
  }

  DateTime? _taskTime(TaskItem t, String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final full = DateTime.tryParse(raw);
    if (full != null && raw.contains('-')) return full;
    final hm = raw.split(':');
    if (hm.length < 2 || t.dueDate == null) return null;
    final base = DateTime.tryParse(t.dueDate!);
    if (base == null) return null;
    final h = int.tryParse(hm[0]);
    final m = int.tryParse(hm[1]);
    if (h == null || m == null) return null;
    return DateTime(base.year, base.month, base.day, h, m);
  }

  Future<List<DateSource>> _loadDates() async {
    final d = await _ref.read(appDbProvider).db;
    final rows = await d.query('dates_items');
    return rows
        .map((r) => DateSource(
              r['id'] as int,
              r['title'] as String,
              r['date_iso'] as String,
              r['remind_days'] as int?,
              r['remind_time'] as String?,
            ))
        .toList();
  }

  Future<void> send() async {
    final native = _ref.read(nativeChannelProvider);
    final ns = _ref.read(notifSettingsProvider);
    List<NotifEntry> list = const [];
    try {
      final tasks = _ref
          .read(tasksProvider)
          .map((t) => TaskSource(
                t.id,
                t.title,
                t.done,
                _taskTime(t, t.startTime),
                _taskTime(t, t.endTime),
                null,
              ))
          .toList();
      list = buildNotifications(
        on: ns.on,
        datesOn: ns.dates,
        taskStartOn: ns.tstart,
        taskEndOn: ns.tend,
        leadMin: ns.lead,
        dates: await _loadDates(),
        tasks: tasks,
      );
    } catch (_) {}
    lastCount = list.length;
    await native.notifSync(jsonEncode(list.map((e) => e.toJson()).toList()));
  }
}

final notifSyncProvider = Provider<NotifSyncService>((ref) => NotifSyncService(ref));
