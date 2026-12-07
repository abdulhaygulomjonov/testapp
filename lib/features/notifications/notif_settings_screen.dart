import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/native_bridge/native_channel.dart';
import '../../core/widgets/modal_sheet.dart';
import 'notif_settings.dart';
import 'notif_sync_service.dart';

/// Eski "Bildirishnomalar" sozlamalari (renderNt) — Android bilan ulangan.
class NotifSettingsScreen extends ConsumerStatefulWidget {
  const NotifSettingsScreen({super.key});

  @override
  ConsumerState<NotifSettingsScreen> createState() => _NotifSettingsScreenState();
}

class _NotifSettingsScreenState extends ConsumerState<NotifSettingsScreen> {
  String _soundInfo = '';
  Map<String, dynamic> _perm = {};

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final native = ref.read(nativeChannelProvider);
    final info = await native.soundInfo();
    final perm = await native.permState();
    if (!mounted) return;
    var name = '';
    try {
      final m = jsonDecode(info ?? '{}') as Map<String, dynamic>;
      if (m['has'] == true) {
        name = (m['name'] as String?)?.trim().isNotEmpty == true ? m['name'] as String : 'Tanlangan';
      }
    } catch (_) {}
    setState(() {
      _soundInfo = name;
      _perm = perm;
    });
  }

  Future<void> _set(NotifSettings next) async {
    await ref.read(notifSettingsProvider.notifier).update(next);
    final native = ref.read(nativeChannelProvider);
    if (next.on) await native.perm('notif');
    ref.read(notifSyncProvider).schedule();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final s = ref.watch(notifSettingsProvider);
    final native = ref.read(nativeChannelProvider);
    final count = ref.read(notifSyncProvider).lastCount;
    final notifGranted = _perm['notif'] == true;

    Widget sw(String title, bool v, ValueChanged<bool> on, {String? sub}) => SwitchListTile(
          value: v,
          onChanged: on,
          activeColor: t.ac,
          title: Text(title, style: TextStyle(color: t.tx, fontWeight: FontWeight.w700)),
          subtitle: sub == null ? null : Text(sub, style: TextStyle(color: t.mu, fontSize: 12.5)),
        );

    Widget btn(String title, IconData icon, VoidCallback onTap, {String? value}) => ListTile(
          leading: Icon(icon, color: t.ac),
          title: Text(title, style: TextStyle(color: t.tx, fontWeight: FontWeight.w700)),
          trailing: value == null ? null : Text(value, style: TextStyle(color: t.mu, fontSize: 13)),
          onTap: onTap,
        );

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        foregroundColor: t.tx,
        elevation: 0,
        title: const Text('Bildirishnomalar', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          Container(
            decoration: BoxDecoration(
              color: t.card,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: t.bd),
            ),
            child: Column(
              children: [
                sw('Bildirishnomalar', s.on, (v) => _set(s.copyWith(on: v)),
                    sub: 'Rejalashtirilgan: $count ta'),
                sw('Muhim sanalar', s.dates, (v) => _set(s.copyWith(dates: v))),
                sw('Vazifa boshlanishi', s.tstart, (v) => _set(s.copyWith(tstart: v))),
                sw('Vazifa tugashi', s.tend, (v) => _set(s.copyWith(tend: v))),
                ListTile(
                  title: Text('Tugashidan oldin', style: TextStyle(color: t.tx, fontWeight: FontWeight.w700)),
                  trailing: DropdownButton<int>(
                    value: const [0, 5, 10, 15, 30, 60, 120, 1440].contains(s.lead) ? s.lead : 30,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 0, child: Text('Aynan vaqtida')),
                      DropdownMenuItem(value: 5, child: Text('5 daqiqa')),
                      DropdownMenuItem(value: 10, child: Text('10 daqiqa')),
                      DropdownMenuItem(value: 15, child: Text('15 daqiqa')),
                      DropdownMenuItem(value: 30, child: Text('30 daqiqa')),
                      DropdownMenuItem(value: 60, child: Text('1 soat')),
                      DropdownMenuItem(value: 120, child: Text('2 soat')),
                      DropdownMenuItem(value: 1440, child: Text('1 kun')),
                    ],
                    onChanged: (v) {
                      if (v != null) _set(s.copyWith(lead: v));
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: t.card,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: t.bd),
            ),
            child: Column(
              children: [
                btn('Ruxsat holati', Icons.verified_user_outlined, () async {
                  await native.perm('notif');
                  await _refresh();
                }, value: notifGranted ? 'Yoqilgan' : 'Yoqish'),
                btn('Sinov (5 soniyadan so‘ng)', Icons.notifications_active_outlined, () async {
                  final ok = await native.notifTest();
                  if (!context.mounted) return;
                  showAppToast(context, ok ? 'Sinov bildirishnomasi 5 soniyada keladi' : 'Bildirishnoma ruxsati yo‘q');
                }),
                btn('Ovoz tanlash', Icons.music_note_outlined, () async {
                  await native.soundPick();
                  await Future<void>.delayed(const Duration(seconds: 1));
                  await _refresh();
                }, value: _soundInfo.isEmpty ? 'Standart' : _soundInfo),
                btn('Ovozni tinglash', Icons.play_arrow_rounded, () => native.soundPreview()),
                btn('Standart ovozga qaytish', Icons.restart_alt_rounded, () async {
                  await native.soundClear();
                  await _refresh();
                }),
                btn('Android bildirishnoma sozlamalari', Icons.settings_outlined, () => native.notifSettings()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
