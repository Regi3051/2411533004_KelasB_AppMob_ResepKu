# Dokumentasi Migrasi Database SQLite — Modul Praktikum 9

- **NIM:** 2411533004
- **Nama:** Regi Heksa Ananda
- **File Database:** `resepku.db` (tabel `favorites`)
- **Implementasi:** `lib/data/favorite_database.dart` & `lib/models/favorite.dart`

## 1. Evolusi Skema Tabel `favorites`

| Versi | Commit Referensi | Kolom | Perubahan |
|---|---|---|---|
| **v1** (Bagian B) | `2907b48` | `id`, `name`, `data`, `saved_at` | Skema awal (`id INTEGER PRIMARY KEY`, `name TEXT NOT NULL`, `data TEXT NOT NULL`, `saved_at INTEGER NOT NULL`). |
| **v2** (Bagian C) | `9365f88` | + `note` | Menambah `note TEXT NOT NULL DEFAULT ''` untuk catatan pribadi melalui `ALTER TABLE`. |
| **v3** (Latihan 3) | `262c16c` | + `cooked_count` | Menambah `cooked_count INTEGER NOT NULL DEFAULT 0` untuk melacak berapa kali resep dimasak. |

## 2. Logika `onCreate` (Instalasi Baru)

Instalasi baru langsung membuat tabel dengan seluruh kolom versi 3:

```sql
CREATE TABLE favorites (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  data TEXT NOT NULL,
  note TEXT NOT NULL DEFAULT '',
  saved_at INTEGER NOT NULL,
  cooked_count INTEGER NOT NULL DEFAULT 0
)
```

## 3. Logika `onUpgrade` (Peningkatan Bertahap Tanpa Kehilangan Data)

Blok `if` ditulis **berurutan** (bukan `else if`) agar perangkat yang melompati versi (misalnya dari v1 langsung ke v3) tetap menjalankan seluruh langkah migrasi:

```dart
Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
  if (oldVersion < 2) {
    await db.execute(
      "ALTER TABLE $_table ADD COLUMN note TEXT NOT NULL DEFAULT ''",
    );
  }
  if (oldVersion < 3) {
    await db.execute(
      'ALTER TABLE $_table ADD COLUMN cooked_count INTEGER NOT NULL DEFAULT 0',
    );
  }
}
```

## 4. Operasi Pembaruan `cooked_count`

```dart
@override
Future<void> incrementCooked(int id) async {
  final db = await _database;
  await db.rawUpdate(
    'UPDATE $_table SET cooked_count = cooked_count + 1 WHERE id = ?',
    [id],
  );
}
```

## 5. Verifikasi Migrasi (`sqflite_common_ffi`)

Migrasi diuji secara nyata terhadap file database SQLite sementara di `test/favorite_database_test.dart`:

1. **`migrasi versi 1 ke 3 tidak menghapus data dan mengisi default`** — membuat file SQLite v1 berisi baris `Rendang`, membukanya dengan `FavoriteDatabase` v3, memverifikasi `Rendang` tetap ada, `note == ''`, `cookedCount == 0`, lalu memverifikasi `updateNote(1, 'Pedas')` dan `incrementCooked(1)` berhasil.
2. **`migrasi versi 2 ke 3 mempertahankan catatan dan menambah cooked_count`** — membuat file SQLite v2 berisi baris `Rendang` dengan catatan `'Kurangi garam'`, membukanya dengan `FavoriteDatabase` v3, memverifikasi catatan tetap `'Kurangi garam'`, `cookedCount == 0`, lalu memverifikasi `incrementCooked(1)` menaikkan menjadi `1`.

> **Catatan Lingkungan:** Verifikasi runtime dilakukan dengan mesin SQLite asli melalui `sqflite_common_ffi` (bukan emulator Android) karena Android SDK di mesin pengembangan memiliki mismatch NDK (`30.0.16248370` terpasang, Gradle meminta `28.2.13676358`) sehingga `flutter build apk --debug` tidak dapat dijalankan tanpa mengubah konfigurasi SDK/Gradle.
