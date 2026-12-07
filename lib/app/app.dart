import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/native_bridge/native_channel.dart';
import '../core/native_bridge/system_bars.dart';
import '../core/storage/prefs_store.dart';
import '../features/notifications/notif_settings.dart';
import '../features/notifications/notif_sync_service.dart';
import '../features/tasks/tasks_screen.dart';
import '../core/widgets/bottom_nav.dart';
import '../core/widgets/top_bar.dart';
import '../features/calculator/calculator_screen.dart';
import '../features/dates/dates_screen.dart';
import '../features/drawer_apps/app_drawer.dart';
import '../features/drawer_apps/apps_screen.dart';
import '../features/export/export_screen.dart';
import '../features/focus/focus_screen.dart';
import '../features/forty_days/forty_days_screen.dart';
import '../features/home/home_screen.dart';
import '../features/library/daloil_screen.dart';
import '../features/library/mutolaa_screen.dart';
import '../features/mini_apps/group_journal_screen.dart';
import '../features/mini_apps/zikr_screen.dart';
import '../features/notes/notes_screen.dart';
import '../features/onboarding/pin_lock_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/stats/stats_screen.dart';
import '../features/store/store_overlay.dart';
import '../features/tables/table_grid_screen.dart';
import '../features/tables/tables_list_screen.dart';
import '../features/tasks/tasks_screen.dart';
import '../features/timeline_editor/timeline_editor_screen.dart';
import '../features/vault/vault_screen.dart';
import 'back_handler.dart';
import 'l10n/strings_uz.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'theme/app_tokens.dart';

class MadeenaApp extends ConsumerStatefulWidget {
  const MadeenaApp({super.key});

  @override
  ConsumerState<MadeenaApp> createState() => _MadeenaAppState();
}

class _MadeenaAppState extends ConsumerState<MadeenaApp> with WidgetsBindingObserver {
  Timer? _autoThemeTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _autoThemeTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    // Ilova ochilganda bildirishnomalarni Android bilan sinxronlash.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(notifSyncProvider).schedule();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(() => _now = DateTime.now());
      ref.read(notifSyncProvider).schedule();
    } else if (state == AppLifecycleState.paused) {
      ref.read(notifSyncProvider).flush();
    }
  }

  @override
  void dispose() {
    _autoThemeTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Brightness _resolveBrightness(UserPrefs prefs) {
    switch (prefs.theme) {
      case 'dark':
        return Brightness.dark;
      case 'light':
        return Brightness.light;
      case 'auto':
      default:
        return AppTheme.isAutoDark(prefs.dk, prefs.lt, _now)
            ? Brightness.dark
            : Brightness.light;
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(prefsProvider);
    final brightness = _resolveBrightness(prefs);
    final theme = AppTheme.build(brightness: brightness);

    // Vazifalar yoki sozlamalar o'zgarsa — bildirishnomalarni qayta tuzish.
    ref.listen(tasksProvider, (_, __) => ref.read(notifSyncProvider).schedule());
    ref.listen(notifSettingsProvider, (_, __) => ref.read(notifSyncProvider).schedule());

    // Status bar / navigatsiya paneli rangi (eski A_.bar + winBg).
    final bgColor = brightness == Brightness.dark ? AppTokens.dark.bg : AppTokens.light.bg;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SystemBars.apply(ref.read(nativeChannelProvider), bgColor);
    });

    return MaterialApp(
      title: StringsUz.appName,
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: const AppBackHandler(
        child: _MadeenaShell(),
      ),
    );
  }
}

class _MadeenaShell extends ConsumerWidget {
  const _MadeenaShell();

  Widget _buildBody(NavState nav) {
    if (nav.inMiniApp) {
      return switch (nav.app) {
        MiniApp.zikr => const ZikrScreen(),
        MiniApp.dates => const DatesScreen(),
        MiniApp.acts => const TimelineEditorScreen(),
        MiniApp.mut => const DaloilScreen(),
        MiniApp.lib => const MutolaaScreen(),
        MiniApp.sunnat => const GroupJournalScreen(moduleKey: 'sn', moduleTitle: 'Sunnat'),
        MiniApp.quron => const GroupJournalScreen(moduleKey: 'qr', moduleTitle: 'Qur’on'),
        MiniApp.tazkiyatun => const GroupJournalScreen(moduleKey: 'tn', moduleTitle: 'Tazkiyatun nafs'),
        MiniApp.mujoohadat => const GroupJournalScreen(moduleKey: 'mj', moduleTitle: 'Mujoohadat ush-Shaytoon'),
        MiniApp.iymon => const GroupJournalScreen(moduleKey: 'imn', moduleTitle: 'Iymon'),
        MiniApp.islom => const GroupJournalScreen(moduleKey: 'isl', moduleTitle: 'Islom'),
        MiniApp.ehson => const GroupJournalScreen(moduleKey: 'eh', moduleTitle: 'Ehson'),
        MiniApp.calculator => const CalculatorScreen(),
        MiniApp.notes => const NotesScreen(),
        MiniApp.exportData => const ExportScreen(),
        MiniApp.vault => const VaultScreen(),
        MiniApp.tables => nav.openTableId != null ? TableGridScreen(tableId: nav.openTableId!) : const TablesListScreen(),
        MiniApp.launcher => const Center(child: Text('Bosh ekran')),
        MiniApp.none => const HomeScreen(),
      };
    }

    return switch (nav.tab) {
      MainTab.home => const HomeScreen(),
      MainTab.tasks => const TasksScreen(),
      MainTab.focus => const FocusScreen(),
      MainTab.stats => const StatsScreen(),
      MainTab.f40 => const FortyDaysScreen(),
      MainTab.apps => const AppsScreen(),
      MainTab.settings => const SettingsScreen(),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final nav = ref.watch(navProvider);

    if (!nav.unlocked) {
      return const PinLockScreen();
    }

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                AppTopBar(
                  onOpenShop: () => showStoreModal(context, ref, initialTab: 0),
                  onOpenBadges: () => showStoreModal(context, ref, initialTab: 1),
                  onOpenChars: () => showStoreModal(context, ref, initialTab: 2),
                  onOpenVault: () => ref.read(navProvider.notifier).openApp(MiniApp.vault),
                ),
                Expanded(child: _buildBody(nav)),
              ],
            ),
          ),
          if (nav.showBottomBar)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: AppBottomNav(),
              ),
            ),
          if (nav.drawerOpen) const AppDrawer(),
        ],
      ),
    );
  }
}
