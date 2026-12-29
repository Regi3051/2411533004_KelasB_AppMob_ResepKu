# Hasil Pengujian — Modul Praktikum 7 (ResepKu)

**Nama:** Regi Heksa Ananda  
**NIM:** 2411533004  
**Branch:** `praktikum7`  

---

## Ringkasan Metode Pengujian & Keterbatasan Lingkungan
- **Analisis Statis:** `flutter analyze` → `No issues found!`
- **Pengujian Otomatis (Widget Test):** `flutter test` (`verify_modul7_test.dart`, viewport ponsel `412×892`) → `All tests passed!`
- **Kompilasi Build:** `flutter build web` → `√ Built build\web`
- **Keterbatasan Android Emulator:** Pengujian langsung pada Android Emulator/perangkat Android belum dapat dijalankan karena Android SDK lokal belum memasang NDK `28.2.13676358` (hanya tersedia `30.0.16248370`). Oleh karena itu, pengujian mode pesawat (offline fisik) dan pemuatan gambar jaringan langsung dari `cdn.dummyjson.com` pada Android dicatat sebagai keterbatasan lingkungan, sedangkan *error state* fallback `assets/images/placeholder.png` diverifikasi otomatis lewat respons HTTP 400 pada `TestWidgetsFlutterBinding`.

---

## Checkpoint 1 — Asset Gambar, Logo, dan Font Poppins
| Kriteria | Status | Bukti |
|---|---|---|
| Folder `assets/images/` (`logo.png`, `placeholder.png`) & `assets/fonts/` (`Poppins-Regular.ttf`, `Poppins-Medium.ttf`, `Poppins-Bold.ttf`) terdaftar di `pubspec.yaml` | Sesuai | `flutter pub get` sukses & asset terverifikasi |
| `fontFamily: 'Poppins'` aktif pada `theme` dan `darkTheme` | Sesuai | Widget test memverifikasi `bodyMedium?.fontFamily == 'Poppins'` |
| Logo `assets/images/logo.png` tampil di `AppBar` `HomePage` bersama teks `ResepKu` | Sesuai | Widget test memverifikasi widget `Image` di `AppBar` |
| `IdentityFooter` (`2411533004 • Regi Heksa Ananda`) tampil | Sesuai | Widget test memverifikasi teks footer di seluruh halaman |

## Checkpoint 2 — `ListView.builder`, Thumbnail, dan Error State
| Kriteria | Status | Bukti |
|---|---|---|
| `HomePage` menggunakan `ListView.builder` (mode awal list) | Sesuai | Widget test menemukan `ListView` dan 6 `RecipeTile` |
| `RecipeTile` menampilkan thumbnail `56×56` rounded (`ClipRRect`) via `RecipeImage(cacheWidth: 168)` | Sesuai | Widget test memverifikasi 6 `RecipeImage` dengan `cacheWidth == 168` |
| Loading state di `RecipeImage` menggunakan `ColoredBox` + `Icons.restaurant_menu` | Sesuai | Diimplementasikan pada `lib/widgets/recipe_image.dart` dengan guard `if (loadingProgress == null) return child;` |
| Error state menampilkan `assets/images/placeholder.png` tanpa error merah | Sesuai (Widget Test) | Diverifikasi lewat HTTP 400 pada `TestWidgetsFlutterBinding` menampilkan `AssetImage('assets/images/placeholder.png')` |

## Checkpoint 3 & Tabel Pengujian Langkah D.2
| No | Skenario | Hasil yang Diharapkan | Status |
|---|---|---|---|
| 1 | Buka aplikasi | Logo di AppBar, font Poppins, thumbnail foto di setiap resep | Sesuai |
| 2 | Tekan tombol grid di AppBar | Resep tampil sebagai kartu dua kolom (`crossAxisCount: 2`, `mainAxisSpacing: 8`, `crossAxisSpacing: 8`, `childAspectRatio: 3 / 4`); ikon berubah menjadi list (`Icons.view_list`, tooltip `'Tampilan list'`) | Sesuai |
| 3 | Di mode grid, tap ikon hati pada Margherita | Ikon hati merah dan badge favorit bertambah menjadi `1` | Sesuai |
| 4 | Kembali ke mode list | Ikon hati Margherita tetap merah (`Icons.favorite`) | Sesuai |
| 5 | Tap kartu Alfredo di mode grid | Halaman Detail terbuka dengan foto besar di atas (`SliverAppBar` + `CachedNetworkImage`, menggantikan `AspectRatio 16:9` setelah Latihan 3) dan footer identitas | Sesuai |
| 6 | Aktifkan mode pesawat, tutup dan buka aplikasi | Gambar placeholder tampil tanpa error merah | Sebagian (error fallback terverifikasi via HTTP 400 widget test; uji mode pesawat fisik Android tertahan NDK `28.2.13676358`) |

## Pengujian Latihan 1 — Filter Cuisine (`ChoiceChip`)
| Skenario | Hasil | Status |
|---|---|---|
| Deretan chip dinamis di `SizedBox(height: 56)` horizontal (`Semua` + cuisine unik dari `dummyRecipes`) | Tampil tanpa overflow | Sesuai |
| Pilih `Italian` di mode list | Hanya 2 resep tampil (`Classic Margherita Pizza` & `Chicken Alfredo Pasta`) | Sesuai |
| Beralih ke mode grid saat `Italian` aktif | Tetap hanya 2 kartu `RecipeGridCard` yang tampil | Sesuai |
| Pilih `Semua` | Seluruh 6 resep kembali tampil | Sesuai |

## Pengujian Latihan 2 — Halaman Favorit (`ListView.separated` + `Dismissible`)
| Skenario | Hasil | Status |
|---|---|---|
| Pemisah antar item | `Divider` tampil di antara item favorit (`ListView.separated`) | Sesuai |
| Thumbnail foto | `RecipeImage(cacheWidth: 168)` tampil pada setiap item favorit | Sesuai |
| Geser kiri item Margherita (`Dismissible` dengan `ValueKey(1)`) | Item terhapus dari favorit dan `SnackBar` `"Classic Margherita Pizza dihapus dari favorit"` muncul | Sesuai |
| Tombol `Hapus semua` + `AlertDialog` | Tetap berfungsi menghapus sisa favorit dan menampilkan empty state | Sesuai |

## Pengujian Latihan 3 (Bonus) — `SliverAppBar` & `cached_network_image`
| Skenario | Hasil | Status |
|---|---|---|
| Kompatibilitas versi Flutter | Flutter `3.47.2` (`>= 3.44`), `cached_network_image: ^4.1.2` terpasang | Sesuai |
| Struktur `DetailPage` | `CustomScrollView` dengan `SliverAppBar(pinned: true, expandedHeight: 260)`, `FlexibleSpaceBar` + `CachedNetworkImage`, `SliverToBoxAdapter` (meta, porsi, kalori, judul `Bahan`), dan `SliverList.builder` (daftar bahan) | Sesuai |
| Footer identitas & favorit di `DetailPage` | Tetap tampil dan berfungsi normal | Sesuai |
