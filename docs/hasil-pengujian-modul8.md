# Hasil Pengujian — Modul Praktikum 8 (ResepKu)

**Nama:** Regi Heksa Ananda  
**NIM:** 2411533004  
**Branch:** `praktikum8`  

---

## Ringkasan Metode Pengujian & Keterbatasan Lingkungan
- **Analisis Statis:** `flutter analyze` → `No issues found!`
- **Unit Test Tanpa Internet (`MockClient`):** `flutter test test/recipe_service_test.dart` → `All tests passed!` (6/6 test lulus)
- **Pengujian Integrasi Widget (E2E dengan `MockClient`):** `verify_modul8_e2e_test.dart` (viewport `412×892`) → `All tests passed!`
- **Pengujian Endpoint API Langsung (`https://dummyjson.com`):**
  - `GET /recipes?limit=50` → `200 OK`, `count: 50`, `total: 50`, contoh resep ke-7: `Tomato Basil Bruschetta` (tidak ada di 6 resep dummy Modul 6).
  - `GET /recipes/search?q=pasta` → `200 OK`, `count: 3`, hasil pertama: `Chicken Alfredo Pasta`.
  - `GET /recipes/search?q=zzznotfound` → `200 OK`, `count: 0`.
  - `POST /recipes/add` (`Rendang`, `Indonesian`, `180`) → `201 Created`, `id: 51`.
  - `PUT /recipes/1` (`Margherita Spesial`) → `200 OK`, `name: "Margherita Spesial"`.
  - `DELETE /recipes/1` → `200 OK`, `isDeleted: true`.
- **Keterbatasan Android Emulator:** Pengujian interaktif mode pesawat fisik dan gesture *pull-to-refresh* langsung di Android Emulator tidak dapat dijalankan di mesin lokal karena Android SDK hanya memiliki NDK `30.0.16248370` sedangkan build APK Flutter meminta NDK `28.2.13676358`.

---

## Checkpoint 1 — Data dari Server & Bagian Langkah
- Indikator loading (`CircularProgressIndicator`) tampil saat request `GET` pertama kali dijalankan (`snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData`).
- API mengembalikan `50` resep (termasuk resep di luar 6 data dummy Modul 6, misalnya `Tomato Basil Bruschetta`, `id: 7`).
- `DetailPage` (versi `SliverAppBar`) menampilkan bagian **`Langkah`** menggunakan `SliverToBoxAdapter` dan `SliverList.builder` lengkap dengan `CircleAvatar` bernomor langkah.
- `IdentityFooter` (`2411533004 • Regi Heksa Ananda`) tampil di seluruh halaman.

## Checkpoint 2 — Error State & Pull-to-Refresh
- Widget `ErrorView` menampilkan ikon `Icons.wifi_off`, pesan error, dan tombol `Coba lagi` (`FilledButton.icon` dengan `Icons.refresh`) yang memanggil `_reload()`.
- `RefreshIndicator` membungkus daftar resep pada `HomePage` dengan `onRefresh: _refresh`, dan kondisi loading `waiting && !hasData` mempertahankan data lama selama refresh berlangsung.
- **Catatan:** Pengujian mode pesawat fisik pada Android Emulator belum dilakukan langsung karena kendala NDK `28.2.13676358`.

## Checkpoint 3 — POST (`AddRecipePage`)
- Saat tombol `Simpan` ditekan dengan form kosong, validator menampilkan **`Wajib diisi`** pada nama resep dan cuisine serta **`Isi dengan angka lebih dari 0`** pada waktu memasak, dan request `POST` tidak dikirim.
- Saat diisi `Rendang`, `Indonesian`, `180`, `addRecipe()` mengirim `POST /recipes/add`, form ditutup mengembalikan objek `Recipe`, dan `SnackBar` menampilkan:
  `"Rendang" diterima server dengan id 51. dummyjson hanya menyimulasikan penyimpanan.`
- Karena `dummyjson.com` hanya menyimulasikan penyimpanan, `Rendang` tidak muncul kembali saat daftar dimuat ulang.

---

## Tabel Pengujian Langkah D.1 (Tujuh Skenario)

| No | Skenario | Hasil yang Diharapkan | Status |
|---|---|---|---|
| 1 | Buka aplikasi | Indikator loading, lalu 50 resep dari server | Sesuai (Widget test + live `GET` 50 resep) |
| 2 | Tandai dua resep sebagai favorit, lalu tarik untuk refresh | Ikon hati kedua resep tetap merah dan badge tetap 2 | Sesuai (pencocokan by `id` di `FavoriteProvider`; refresh fisik Android tertahan NDK) |
| 3 | Tekan tombol grid, lalu kembali ke list | Tidak ada indikator loading baru | Sesuai (`fetchCalls` tetap `1` pada widget test) |
| 4 | Buka detail salah satu resep | Foto, porsi, bahan, dan langkah memasak tampil | Sesuai (widget test) |
| 5 | Mode pesawat, lalu hot restart | `ErrorView` dengan tombol `"Coba lagi"` | Sebagian (`ErrorView` & retry terimplementasi dan diverifikasi pada skenario error; mode pesawat fisik tertahan NDK) |
| 6 | Matikan mode pesawat, tekan `"Coba lagi"` | Daftar resep tampil kembali | Sebagian (callback `_reload` terhubung ke `onRetry`; uji jaringan fisik Android tertahan NDK) |
| 7 | Kirim resep baru melalui tombol `+` | `SnackBar` berisi id dari server | Sesuai (widget test + live `POST` → `id: 51`) |

---

## Pengujian Latihan 1 — Pencarian (`SearchPage`)
- Kondisi awal menampilkan `'Ketik nama resep lalu tekan Enter.'`.
- Query `'pizza'` menampilkan hasil `Classic Margherita Pizza` dengan status favorit tersinkron (`Icons.favorite`).
- Query `'zzz'` menampilkan `'Resep tidak ditemukan.'` (live API `q=zzznotfound` juga mengembalikan `0` resep).
- Respons HTTP `500` menampilkan `ErrorView` dengan tombol `Coba lagi`.

## Pengujian Latihan 2 — `PUT` & `DELETE` (`DetailPage`)
- Menu **`Ubah nama`** membuka `_RenameDialog` (`StatefulWidget` agar `TextEditingController` di-dispose dengan aman setelah transisi dialog selesai), mengirim `PUT /recipes/1`, dan menampilkan `SnackBar`: `Nama diubah menjadi "Margherita Spesial" (simulasi dummyjson).`
- Menu **`Hapus`** membuka `AlertDialog` konfirmasi, mengirim `DELETE /recipes/1`, memeriksa `isDeleted == true`, menampilkan `SnackBar`: `"Classic Margherita Pizza" dihapus (simulasi dummyjson).`, lalu menutup `DetailPage`.
- Baik `PUT` maupun `DELETE` bersifat simulasi pada `dummyjson.com`.

## Pengujian Latihan 3 (Bonus) — Unit Test Tanpa Internet
File `test/recipe_service_test.dart` menggunakan `MockClient` (`package:http/testing.dart`):
1. `Recipe.fromJson` membaca rating `5` (`int`) sebagai `5.0` (`double`) dan mengisi nilai default untuk field yang hilang — **Lulus**.
2. `fetchRecipes` mengembalikan `List<Recipe>` dari respons JSON palsu `200 OK` — **Lulus**.
3. `fetchRecipes` melempar `RecipeServiceException` saat status `404` — **Lulus**.
4. `searchRecipes` meng-encode spasi pada query parameter `q` — **Lulus**.
5. `addRecipe` mengirim `POST` JSON dan mem-parse respons parsial — **Lulus**.
6. `updateRecipe` (`PUT`) dan `deleteRecipe` (`DELETE` `isDeleted: true`) — **Lulus**.
