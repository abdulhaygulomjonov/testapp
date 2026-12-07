import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/storage/prefs_store.dart';
import '../../core/widgets/modal_sheet.dart';
import '../tasks/tasks_screen.dart';

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  int _durationMin = 25;
  String? _selectedTaskTitle;
  bool _running = false;
  int _remainingSec = 25 * 60;
  Timer? _timer;
  int _stars = 0;

  @override
  void initState() {
    super.initState();
    final sp = ref.read(prefsStoreProvider);
    _stars = int.tryParse(sp.getString('nd-stars') ?? '0') ?? 0;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() {
        _running = false;
        _remainingSec = _durationMin * 60;
      });
      return;
    }
    setState(() {
      _running = true;
      _remainingSec = _durationMin * 60;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_remainingSec <= 1) {
        t.cancel();
        final earned = (_durationMin / 5).round().clamp(1, 30);
        setState(() {
          _running = false;
          _remainingSec = _durationMin * 60;
          _stars += earned;
        });
        ref.read(prefsStoreProvider).setString('nd-stars', '$_stars');
        showAppToast(context, 'Tabriklaymiz! +$earned yulduz qo’shildi');
      } else {
        setState(() => _remainingSec--);
      }
    });
  }

  void _pickDuration() {
    if (_running) return;
    showAppModal(
      context: context,
      title: 'Fokus vaqti',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [10, 15, 25, 30, 45, 60, 90].map((m) {
          final sel = _durationMin == m;
          final t = context.tokens;
          return ChoiceChip(
            label: Text('$m daq'),
            selected: sel,
            selectedColor: t.ac,
            labelStyle: TextStyle(color: sel ? t.onAc : t.tx, fontWeight: FontWeight.w700),
            onSelected: (_) {
              setState(() {
                _durationMin = m;
                _remainingSec = m * 60;
              });
              Navigator.of(context).pop();
            },
          );
        }).toList(),
      ),
    );
  }

  void _pickTask() {
    final tasks = ref.read(tasksProvider);
    showAppModal(
      context: context,
      title: 'Vazifa tanlang',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('Vazifa: yo’q'),
            onTap: () {
              setState(() => _selectedTaskTitle = null);
              Navigator.of(context).pop();
            },
          ),
          ...tasks.where((e) => !e.done).take(8).map(
                (task) => ListTile(
                  title: Text(task.title),
                  onTap: () {
                    setState(() => _selectedTaskTitle = task.title);
                    Navigator.of(context).pop();
                  },
                ),
              ),
        ],
      ),
    );
  }

  String _fmtTime(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
      children: [
        Row(
          children: [
            _TopBannerCard(
              title: 'Daraxtlar',
              asset: 'assets/img/trees/tree_1.webp',
              fallbackIcon: Icons.park_rounded,
              onTap: () => showAppToast(context, 'Daraxtlar bo’limi'),
            ),
            const SizedBox(width: 10),
            _TopBannerCard(
              title: 'Orollar',
              asset: 'assets/img/islands/island_1.webp',
              fallbackIcon: Icons.landscape_rounded,
              onTap: () => showAppToast(context, '12 ta orol mavjud'),
            ),
            const SizedBox(width: 10),
            _TopBannerCard(
              title: 'Bog’',
              asset: 'assets/img/garden/garden_1.webp',
              fallbackIcon: Icons.eco_rounded,
              onTap: () => showAppToast(context, 'Bog’ ko’rinishi'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Center(
          child: SizedBox(
            height: 270,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/img/islands/island_1.webp',
                  height: 250,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.landscape_rounded,
                    size: 160,
                    color: t.ac.withValues(alpha: 0.4),
                  ),
                ),
                Positioned(
                  top: 14,
                  right: 52,
                  child: Image.asset(
                    'assets/img/chars/qalb.webp',
                    width: 78,
                    height: 78,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.favorite_rounded,
                      size: 56,
                      color: t.ac,
                    ),
                  ),
                ),
                if (_running)
                  Positioned(
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                      decoration: BoxDecoration(
                        color: t.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: t.bd),
                      ),
                      child: Text(
                        _fmtTime(_remainingSec),
                        style: TextStyle(
                          color: t.tx,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _toggleTimer,
          child: Container(
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _running ? t.rd : const Color(0xFF53B834),
              borderRadius: BorderRadius.circular(28),
              boxShadow: t.cardShadow,
            ),
            child: Text(
              _running ? 'To’xtatish' : 'Boshlash',
              style: const TextStyle(
                color: Color(0xFF14181F),
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SmallChip(
              label: _selectedTaskTitle != null
                  ? 'Vazifa: $_selectedTaskTitle ▾'
                  : 'Vazifa: yo’q ▾',
              onTap: _pickTask,
            ),
            const SizedBox(width: 10),
            _SmallChip(
              label: '$_durationMin daq ▾',
              onTap: _pickDuration,
            ),
          ],
        ),
      ],
    );
  }
}

class _TopBannerCard extends StatelessWidget {
  final String title;
  final String asset;
  final IconData fallbackIcon;
  final VoidCallback onTap;

  const _TopBannerCard({
    required this.title,
    required this.asset,
    required this.fallbackIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            height: 98,
            decoration: BoxDecoration(
              color: const Color(0xFF172030),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: t.bd),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Center(
                    child: Icon(fallbackIcon, color: t.gold, size: 34),
                  ),
                ),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xCC0C121E)],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SmallChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SmallChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: t.bd),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: t.tx,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
