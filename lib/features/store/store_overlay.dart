import '../promo/promo_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/storage/prefs_store.dart';
import '../../core/widgets/modal_sheet.dart';

void showStoreModal(BuildContext context, WidgetRef ref, {int initialTab = 0}) {
  final t = context.tokens;
  final sp = ref.read(prefsStoreProvider);
  final stars = int.tryParse(sp.getString('nd-stars') ?? '0') ?? 0;

  showAppModal(
    context: context,
    title: switch (initialTab) {
      1 => 'Nishonlar',
      2 => 'Personajlar',
      _ => 'Do’kon · $stars ★',
    },
    child: SizedBox(
      height: 320,
      child: DefaultTabController(
        length: 3,
        initialIndex: initialTab,
        child: Column(
          children: [
            TabBar(
              labelColor: t.ac,
              unselectedLabelColor: t.mu,
              indicatorColor: t.ac,
              tabs: const [
                Tab(text: 'Do’kon'),
                Tab(text: 'Nishonlar'),
                Tab(text: 'Personajlar'),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: TabBarView(
                children: [
                  ListView(
                    children: [
                      ListTile(
                        leading: Icon(Icons.landscape_rounded, color: t.ac),
                        title: Text('Yashil orol', style: TextStyle(color: t.tx, fontWeight: FontWeight.w700)),
                        subtitle: Text('50 ★', style: TextStyle(color: t.mu)),
                        trailing: FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: t.ac, foregroundColor: t.onAc),
                          onPressed: () => showAppToast(context, 'Yulduzlar yetarli emas'),
                          child: const Text('Olish'),
                        ),
                      ),
                      ListTile(
                        leading: Icon(Icons.confirmation_number_outlined, color: t.gold),
                        title: Text('Promokod faollashtirish', style: TextStyle(color: t.tx, fontWeight: FontWeight.w700)),
                        onTap: () {
                          Navigator.of(context).pop();
                          showPromoDialog(context, ref);
                        },
                      ),
                    ],
                  ),
                  Center(
                    child: Text('Hali nishonlar ochilmagan', style: TextStyle(color: t.mu)),
                  ),
                  ListView(
                    children: [
                      ListTile(
                        leading: Image.asset('assets/img/chars/qalb.webp', width: 36, height: 36),
                        title: Text('Qalb', style: TextStyle(color: t.tx, fontWeight: FontWeight.w700)),
                        trailing: Icon(Icons.check_circle, color: t.ac),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
