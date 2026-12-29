# Hasil Pengujian — Modul Praktikum 9

- **NIM:** 2411533004
- **Nama:** Regi Heksa Ananda
- **Branch:** `praktikum9`
- **Tanggal Verifikasi:** 30 Desember 2026

## 1. Pemeriksaan Statis & Automated Test

### `flutter analyze`

```text
Analyzing resepku...
No issues found!
```

### `flutter test`

Seluruh **29/29 test lulus** (`All tests passed!`) pada 4 file pengujian:

| File Pengujian | Jumlah Test | Hasil | Cakupan Utama |
|---|---|---|---|
| `test/recipe_service_test.dart` | 6 | Lulus | `Recipe.fromJson`, `GET`, status 404, `search`, `POST`, `PUT`, `DELETE` |
| `test/settings_provider_test.dart` | 6 | Lulus | Default awal, persistensi `isGrid`, pre-stored `isDark`, `notifyListeners`, persistensi `favorite_sort` & fallback nilai tidak valid |
| `test/favorite_database_test.dart` | 8 | Lulus | `insert`/`getAll` terbaru di atas, integritas JSON resep, replace duplikat `id`, `updateNote`, `delete`, `deleteAll`, `incrementCooked`, migrasi v1→v3 & v2→v3 |
| `test/widget_test.dart` | 9 | Lulus | Home 360 dp tanpa overflow + footer identitas, Detail porsi & langkah, persistensi grid & mode gelap, favorit + catatan tersimpan, urutan `Nama A–Z`, hapus semua favorit + dialog + SnackBar, tombol *Sudah dimasak*, hapus favorit dari DetailPage |

> Peringatan `HttpClient` di widget test bersifat wajar (sama seperti dijelaskan pada halaman 25 modul) karena `Image.network` tidak diizinkan mengakses jaringan sungguhan saat `flutter test`.

## 2. Verifikasi Checkpoint 1–3 & Latihan 1–3

| Komponen | Status Implementasi | Bukti Verifikasi |
|---|---|---|
| **Checkpoint 1** (Pengaturan tersimpan) | Selesai (`57ffb7d`) | Unit test `settings_provider_test.dart` + widget test grid & mode gelap dari `InMemorySharedPreferencesAsync`. |
| **Checkpoint 2** (Favorit di SQLite v1) | Selesai (`2907b48`) | Skema v1 di-commit terpisah sebelum migrasi v2; CRUD terverifikasi di `favorite_database_test.dart`. |
| **Checkpoint 3** (Catatan & migrasi v2) | Selesai (`9365f88`) | `Favorite.note`, `copyWith`, `_onUpgrade` `if (oldVersion < 2)`, `_NoteDialog`, `ListView.separated` + `Dismissible` dipertahankan. |
| **Latihan 1** (Urutan favorit tersimpan) | Selesai (`31f2b91`) | `FavoriteSort`, `keyFavoriteSort`, `PopupMenuButton` (`Terbaru disimpan` / `Nama A–Z`), salinan list `[...favorite.items]`. |
| **Latihan 2** (Hapus semua favorit) | Selesai (`0fabc55`) | `deleteAll()` tanpa `where`, `clear()`, `ListTile` + jumlah tersimpan di `SettingsPage`, `AlertDialog`, `context.mounted`, `SnackBar`. |
| **Latihan 3 Bonus** (Migrasi v3 `cooked_count`) | Selesai (`262c16c`) | `_version = 3`, `if (oldVersion < 3)`, `rawUpdate` atomik, label `Dimasak X kali`, tombol `Sudah dimasak`, unit & widget test lulus. |

## 3. Tabel Pengujian Skenario (Langkah D.5 — Halaman 25 Modul)

| No | Skenario | Hasil yang Diharapkan | Status Otomatis (`flutter test`) | Status Emulator Android |
|---|---|---|---|---|
| 1 | Aktifkan mode gelap, tutup dan buka aplikasi | Aplikasi langsung tampil gelap, tanpa berkedip terang | Lulus (`Mode gelap dibaca dari SharedPreferences saat aplikasi dibuka` + `settings_provider_test.dart`) | Belum dijalankan (lihat catatan NDK) |
| 2 | Tekan tombol grid di AppBar, tutup dan buka aplikasi | Tampilan grid tetap aktif | Lulus (`Pilihan grid dibaca dari SharedPreferences saat aplikasi dibuka` + `settings_provider_test.dart`) | Belum dijalankan (lihat catatan NDK) |
| 3 | Tandai dua resep, tutup dan buka aplikasi | Ikon hati dan badge tetap | Lulus (`insert lalu getAll` di `favorite_database_test.dart` + `Favorit dan catatan yang tersimpan tampil saat aplikasi dibuka`) | Belum dijalankan (lihat catatan NDK) |
| 4 | Tulis catatan pada satu favorit, tutup dan buka aplikasi | Catatan tetap ada | Lulus (`updateNote dan delete` + migrasi v2→v3 + widget test catatan tersimpan) | Belum dijalankan (lihat catatan NDK) |
| 5 | Buka detail resep dari halaman Favorit | Bahan dan langkah memasak tampil lengkap | Lulus (`Hapus favorit dari DetailPage...` memverifikasi `Bahan` dan `Langkah` saat dibuka dari Favorit) | Belum dijalankan (lihat catatan NDK) |
| 6 | Hapus favorit dari halaman Detail | Hilang juga dari halaman Favorit dan badge berkurang | Lulus (`Hapus favorit dari DetailPage mengurangi badge dan mengosongkan Favorit`) | Belum dijalankan (lihat catatan NDK) |
| 7 | Mode pesawat, lalu buka halaman Favorit | Favorit tetap tampil (data lokal, tidak butuh internet) | Terverifikasi secara arsitektural & melalui `MemoryFavoriteStore` / `sqflite_common_ffi` tanpa jaringan | Belum dijalankan (lihat catatan NDK) |

## 4. Keterbatasan Lingkungan yang Dilaporkan Secara Transparan

1. **Android Emulator / APK Debug:** `flutter build apk --debug` gagal karena NDK yang dibutuhkan Gradle Flutter (`28.2.13676358`) tidak terpasang di `C:\Users\user\AppData\Local\Android\Sdk\ndk` (hanya versi `30.0.16248370` yang tersedia). Sesuai ketentuan repository, file `android/build.gradle.kts` tidak diubah dan SDK/NDK tidak diinstal tanpa izin pengguna.
2. **Flutter Web:** Sesuai halaman 2 modul, plugin `sqflite` tidak mendukung Flutter Web, sehingga pengujian database SQLite dilakukan dengan `sqflite_common_ffi` pada mesin host Windows.
3. **Windows Desktop:** Toolchain Visual Studio C++ belum lengkap pada mesin host sehingga `flutter build windows --debug` tidak tersedia.
