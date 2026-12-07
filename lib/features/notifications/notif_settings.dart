import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/storage/prefs_store.dart';

/// Eski ilovadagi `nset()` (S.nset) — bildirishnoma sozlamalari.
/// `tracker-nset` kaliti ostida JSON sifatida saqlanadi.
class NotifSettings {
  final bool on; // umumiy kalit
  final bool dates; // muhim sanalar
  final bool tstart; // vazifa boshlanishi
  final bool tend; // vazifa tugashi
  final int lead; // tugashidan necha daqiqa oldin
  final bool live; // namoz vaqti "live" bildirishnomasi

  const NotifSettings({
    this.on = true,
    this.dates = true,
    this.tstart = true,
    this.tend = true,
    this.lead = 30,
    this.live = false,
  });

  factory NotifSettings.fromJson(Map<String, dynamic> j) => NotifSettings(
        on: _b(j['on'], true),
        dates: _b(j['dates'], true),
        tstart: _b(j['tstart'], true),
        tend: _b(j['tend'], true),
        lead: (j['lead'] is num) ? (j['lead'] as num).toInt() : 30,
        live: _b(j['live'], false),
      );

  static bool _b(dynamic v, bool d) {
    if (v == null) return d;
    if (v is bool) return v;
    if (v is num) return v != 0;
    return d;
  }

  Map<String, dynamic> toJson() => {
        'on': on ? 1 : 0,
        'dates': dates ? 1 : 0,
        'tstart': tstart ? 1 : 0,
        'tend': tend ? 1 : 0,
        'lead': lead,
        'live': live ? 1 : 0,
      };

  NotifSettings copyWith({
    bool? on,
    bool? dates,
    bool? tstart,
    bool? tend,
    int? lead,
    bool? live,
  }) =>
      NotifSettings(
        on: on ?? this.on,
        dates: dates ?? this.dates,
        tstart: tstart ?? this.tstart,
        tend: tend ?? this.tend,
        lead: lead ?? this.lead,
        live: live ?? this.live,
      );
}

const String kNotifSettingsKey = 'tracker-nset';

class NotifSettingsNotifier extends StateNotifier<NotifSettings> {
  final PrefsStore _store;
  NotifSettingsNotifier(this._store) : super(_load(_store));

  static NotifSettings _load(PrefsStore s) {
    final raw = s.getString(kNotifSettingsKey);
    if (raw == null || raw.isEmpty) return const NotifSettings();
    try {
      return NotifSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const NotifSettings();
    }
  }

  Future<void> update(NotifSettings next) async {
    state = next;
    await _store.setString(kNotifSettingsKey, jsonEncode(next.toJson()));
  }
}

final notifSettingsProvider =
    StateNotifierProvider<NotifSettingsNotifier, NotifSettings>((ref) {
  return NotifSettingsNotifier(ref.watch(prefsStoreProvider));
});
