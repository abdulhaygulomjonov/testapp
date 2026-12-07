# GAP_ANALYSIS.md — Gemini yozgan Flutter loyihasi vs eski ilova

Manba: `Muslimlifestyle-main` (index.html + 8 ta JS fayl ≈ 715 KB, ≈1135 funksiya, 27 Java sinf, 82 ta NativeApi metodi) va `madeena_flutter_rewrite.zip` (39 Dart fayl, 7804 qator).
Hammasi kod o'qib topilgan; hech narsa ishga tushirilmagan (bu yerda Flutter SDK yo'q).

## A. Build'ni to'sadigan muammolar (1-bosqich)

| # | Muammo | Holat |
|---|--------|-------|
| A1 | `assets/fonts/` yo'q, lekin `pubspec.yaml` shriftlarni talab qiladi → build yiqiladi | CI shriftlarni yuklaydi |
| A2 | `.github/workflows/build.yml` zip ichida `madeena_flutter/` ostida; GitHub uni faqat repo ildizidan o'qiydi | zip ildizi o'zgartirildi |
| A3 | `android/gradle.properties` yo'q (AndroidX/Jetifier) | qo'shildi |
| A4 | Workflow `flutter create` bosqichisiz; `local.properties`/wrapper'ni Flutter o'zi yaratadi, lekin tekshirilmagan | tekshiruv qadamlari qo'shildi |
| A5 | `flutter analyze` xatoga olib kelsa butun build to'xtaydi (hozir `lints` qattiq) | `analyze` ogohlantirishda to'xtamaydi |
| A6 | Testlar (`golden_reference_test`) mavjud bo'lmagan fayllarni kutishi mumkin | tekshiriladi |

## B. Funksiyalar yo'q yoki soxta (2-bosqich va keyingi)

Eng muhimlari birinchi:

1. **Native servislar Dart'dan hech qachon chaqirilmaydi.** Ko'prik (`native_channel.dart`) 81 metod yozilgan, lekin quyidagilar UI'dan umuman chaqirilmaydi:
   `notifSync, notifTest, liveSync, tlQueue, soundCfg/Pick/Clear/Preview, winBg, bar, blkApps/blkState/blkTexts/blkRelease, sx* (fahsh filtri), alGet/alWords/alEnable, lockScreen/lockScrTest/unlockNow, homeDefault/isHome/openSysLauncher, shortcuts/startShortcut, appIcon/appInfo/launchApp, recents, schedGet/schedSave, astGet/astSet, vaultPut/vaultRead, saveState/loadState`.
   Natija: bildirishnomalar, timeline vidjeti, qulf ekrani, bloklash, launcher, status bar rangi — hech biri ishlamaydi.
2. **Fokus bo'limi** (`focus_screen.dart`, 364 qator): "Daraxtlar", "Orollar", "Bog'" — faqat toast chiqaradi, ichi bo'sh. Eskisida 12 orol, bog', daraxt o'sishi, Qalb personaji 12 kadr, yulduz/kubok iqtisodiyoti bor.
3. **Do'kon va nishonlar** (`store_overlay.dart`, 83 qator): sotib olish mantig'i, nishonlar (9), personajlar (31), mavzular (themes) yo'q yoki juda sodda.
4. **Jadvallar** (`table_grid_screen.dart`, 414 qator; eskisida block-04 + block-01 ~ 1500+ qator):
   - rasm ustunlari yo'q (eskisida 41 joyda); `imgRead/imgPick/fmImg` analogi yo'q
   - ustun muharriri (tur, kenglik, ko'chirish, saralash), filtr oynasi (`filDlg/filApply`), saralash
   - katak tanlash, nusxalash/joylash (paste), cheksiz qator, forma rejimi, CSV import/export/ulashish, teglar
5. **Eslatmalar/bildirishnomalar tizimi** (block-05 `nBuild/nSchedule/nSend/liveSend`, block-07 takrorlanish): Dart'da `features/notifications/` papkasi umuman yo'q.
6. **Launcher rejimi** (block-05 `hmO`: ilovalar ro'yxati, papkalar, fon rasmi, surish imo'lari, qulf ekrani timeline'i): `features/launcher/` yo'q.
7. **Zaxira tizimi v2** (block-06): har yozuvda nusxa, 6 soat/60 kun snapshotlar, o'chirish belgilari (`__tomb`), birlashtirish, qo'lda tiklash ekrani — Dart'da faqat bitta JSON snapshot bor.
8. **Takrorlanish modeli** (`rp`: kun/hafta/oy/yil, hafta kunlari, limit): vazifa, 40 kun va eslatmalarda to'liq emas.
9. **Hijriy taqvim (Umm al-Qura)** va **namoz vaqtlari hisobi** (Toshkent standarti, Bomdod 18°, Xufton 17°, Hanafiy Asr): tekshirilganda to'liq emas.
10. **Statistika**: pie/period tanlash, jadvallarni statistikaga qo'shish (`snNt*`, `stw*`) — qisman yoki yo'q.
11. **Mini-ilovalar**: Sunnat/Qur'on/Tazkiyatun/Mujoohadat/Iymon/Islom/Ehson — `group_journal_screen.dart` (240 qator) hammasiga umumiy; eskisida guruhlar, hadis sahifasi, A-/A+ o'lcham, ⋮ menyu, rich text bor.
12. **40 kun** — inson siluetini qo'l bilan aylantirish, har joy uchun alohida shrift o'lchami.
13. **Tayyor vazifalar katalogi** (block-07, ikki kitob asosida) — yo'q.
14. **Yashirin ombor** — uy belgisini 20 soniya bosib turish bilan ochilishi va Drive'ga `vault-*` yuklash.
15. **Parol/PIN** — urinishlar soni, bloklash (`lkFail/lkBlocked`), biometrik oqim.

## C. Bajarilish rejasi

| Bosqich | Mazmun |
|---------|--------|
| 1 | Build'ni chiqarish (A1–A6) — **shu qadam bajarildi** |
| 2 | Native ko'prikni UI'ga ulash: status bar, bildirishnoma/timeline sinxronlash, sozlamalar — **qisman bajarildi** (pastga qarang) |
| 3 | Jadvallar: rasm ustun, filtr, saralash, paste, CSV |
| 4 | Fokus: orollar/daraxtlar/bog', do'kon |
| 5 | Notifications va Launcher modullari |
| 6 | Zaxira v2, takrorlanish, qolgan mini-ilovalar |

Har bosqichdan keyin siz GitHub Actions logini yuborasiz, xatolarni tuzataman.


## D. 2-bosqich holati (qisman)

**Ulandi (kod yozildi, Flutter SDK yo'qligi uchun ishga tushirilmagan):**

- `bar`, `winBg` — status/navigatsiya paneli rangi mavzuga qarab o'rnatiladi (`system_bars.dart`, `app.dart`)
- `notifSync` — eski `nBuild()` ning Dart varianti (`notif_builder.dart`), 900 ms debounce bilan yuboriladi (`notif_sync_service.dart`); vazifa, sana yoki sozlama o'zgarganda, ilova ochilganda va fonga ketganda ishlaydi
- `notifTest`, `soundPick/Clear/Preview/Info`, `perm('notif')`, `permState` — yangi **Bildirishnomalar** ekrani (`notif_settings_screen.dart`), Sozlamalardan ochiladi

**Hali ulanmagan (2-bosqichda qolgan):** `liveSync`, `tlSync/tlQueue`, `blk*`, `sx*`, `al*`, `lockScreen/lockScrTest/unlockNow`, `homeDefault/isHome`, `shortcuts`, `appIcon/appInfo`, `recents`, `schedGet/Save`, `astGet/astSet`, `vaultPut/Read`, `saveState/loadState`.

**Yo'lda topilgan yangi kamchiliklar:**

| # | Muammo |
|---|--------|
| E1 | `tasks` jadvalida tugash vaqti (`end`) yo'q: `TaskItem.endTime` saqlanmaydi, shu sabab "tugashiga X qoldi" bildirishnomasi ishlamaydi |
| E2 | Vazifada eslatma oldindan (`i.n`) maydoni yo'q — `TaskSource.leadMin` hozircha doim `null` |
| E3 | Bildirishnoma ro'yxati faqat vazifa va sanalardan tuziladi; kun bloklari, 40 kun, namoz, maxsus eslatma (memos), Sunnat, kun jadvali hali yo'q |
| E4 | Eski `nBuild` formatiga moslik faqat kod o'qib tekshirilgan; `Notif.kt` bilan haqiqiy qurilmada sinash kerak |
