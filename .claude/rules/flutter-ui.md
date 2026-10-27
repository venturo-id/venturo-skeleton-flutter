---
paths:
  - "**/views/**"
  - "lib/app/global_widgets/**"
---

# View dan widget

- Layar `extends GetView<XController>` dengan constructor `const`, dibungkus
  `AdaptiveScaffold` (bukan `Scaffold`). Susun dari `lib/app/global_widgets/`
  dulu (katalog: `docs/COMPONENTS.md`); widget global baru hanya bila dipakai
  2+ layar.
- Material vs Cupertino hanya lewat `AppPlatform.isCupertino` dan widget di
  `global_widgets/adaptive/` (`docs/ADAPTIVE_UI.md`).
- View tanpa logika bisnis, tanpa `Dio`/repository. Baca state di dalam `Obx`
  sekecil mungkin; setiap `Obx` membaca minimal satu `.value`. Status halaman
  dirender dengan `AppStateView` (loading, empty, error + retry, konten).
- `build()` ikut batas fungsi 50 baris (termasuk baris kosong dan komentar):
  pecah jadi widget privat (`class _Bagian extends StatelessWidget`) di file yang
  sama atau di `views/widgets/`. File widget dinilai sebagai komponen UI:
  maksimal 300 baris.
- Tanpa nilai literal: warna `AppColors`, jarak/radius/ukuran ikon `AppSizes`,
  gaya teks `context.textTheme`, teks `AppStrings`.
- List dinamis memakai `ListView.builder`/`GridView.builder`, bukan
  `Column(children: list.map(...))`.
- `BuildContext` setelah `await` hanya dengan cek `context.mounted`.
