# Observasi Penyimpanan Lokal — Modul Praktikum 9

- **NIM:** 2411533004
- **Nama:** Regi Heksa Ananda
- **Branch:** `praktikum9` (lanjutan dari `praktikum8`)

## 1. Perbandingan Strategi Penyimpanan

| Data Aplikasi | Mekanisme Penyimpanan | Alasan Pemilihan |
|---|---|---|
| Mode gelap (`is_dark`) | `SharedPreferencesAsync` | Nilai boolean tunggal (key–value kecil), tidak memerlukan relasi tabel atau query kompleks. |
| Tampilan grid (`is_grid`) | `SharedPreferencesAsync` | Preferensi UI sederhana bertipe `bool`. |
| Urutan favorit (`favorite_sort`) | `SharedPreferencesAsync` | Disimpan sebagai `String` (`value.name`) dan dipulihkan dengan `FavoriteSort.values.asNameMap()[sortName] ?? FavoriteSort.newest`. |
| Daftar resep favorit | SQLite (`sqflite` — `resepku.db`) | Data terstruktur multi-baris berisi `id`, `name`, `data` (JSON resep lengkap), `saved_at`, `note`, dan `cooked_count`. |

## 2. Daftar Dependency Modul 9

| Package | Kategori | Versi Terpasang | Kegunaan |
|---|---|---|---|
| `shared_preferences` | `dependencies` | `^2.5.6` | API `SharedPreferencesAsync` untuk menyimpan pengaturan lokal. |
| `sqflite` | `dependencies` | `^2.4.8` | Database SQLite lokal di Android/iOS/macOS. |
| `path` | `dependencies` | `^1.9.1` | Menggabungkan path folder database dan nama file `resepku.db`. |
| `sqflite_common_ffi` | `dev_dependencies` | `^2.4.8` | Menjalankan pengujian SQLite nyata di komputer tanpa emulator. |
| `shared_preferences_platform_interface` | `dev_dependencies` | `^2.4.2` | Menyediakan `InMemorySharedPreferencesAsync` untuk pengujian. |

## 3. Arsitektur Lapisan Penyimpanan

- `SettingsProvider` menerima `SharedPreferencesAsync? prefs` (dependency injection) dan menyimpan cache `_isGrid`, `_isDark`, serta `_favoriteSort` agar `build()` dapat membacanya tanpa `await`.
- `FavoriteStore` (`abstract interface class`) mendefinisikan kontrak CRUD (`getAll`, `insert`, `updateNote`, `incrementCooked`, `delete`, `deleteAll`).
- `FavoriteDatabase` mengimplementasikan `FavoriteStore` dengan SQLite (`resepku.db`), sedangkan `MemoryFavoriteStore` di `test/fakes.dart` mengimplementasikannya di memori untuk widget test.
- `FavoriteProvider` menerima `FavoriteStore` dan mengubah state memori + memanggil `notifyListeners()` terlebih dahulu sebelum menulis ke penyimpanan asinkron.
- File lama `lib/providers/theme_provider.dart` telah dihapus dan seluruh penggunanya digantikan oleh `SettingsProvider`.
- Footer identitas (`2411533004  •  Regi Heksa Ananda`) tetap terpasang pada seluruh halaman melalui `MaterialApp.builder` (`IdentityFooter`).
