# Pertanyaan Analisis — Modul Praktikum 8 (ResepKu)

**Nama:** Regi Heksa Ananda  
**NIM:** 2411533004  

---

## Pertanyaan 1 — Status Favorit Tetap Benar Setelah Refresh
Meskipun setiap proses refresh mengambil JSON baru dari server dan membentuk objek `Recipe` baru lewat `Recipe.fromJson()`, status favorit tetap akurat karena `FavoriteProvider` (dari Modul 6) membandingkan resep berdasarkan **`id`** (`_items.any((r) => r.id == recipe.id)` dan `_items.removeWhere((r) => r.id == recipe.id)`), bukan berdasarkan referensi atau identitas objek di memori. Selama `id` resep dari server sama (misalnya `id: 1` untuk *Classic Margherita Pizza*), `isFavorite(recipe)` tetap mengembalikan `true` dan badge favorit tetap menampilkan jumlah yang sama.

## Pertanyaan 2 — Mengapa Menekan Tombol Grid Tidak Memunculkan Loading Baru
Menekan tombol grid hanya memanggil `setState(() => _isGrid = !_isGrid)` dan tidak memanggil `_reload()`, sehingga `FutureBuilder` tetap memakai objek `_recipesFuture` yang dibuat satu kali di `initState()` dan sudah berstatus selesai (*done* dengan data). Apabila `context.read<RecipeService>().fetchRecipes()` ditulis langsung di dalam `build()`, setiap `setState()` (termasuk mengganti mode list/grid atau memilih filter `ChoiceChip`) akan membuat `Future` baru, mengirim ulang request HTTP `GET` ke server tanpa perlu, dan memicu ulang *loading state* di UI.

## Pertanyaan 3 — Keuntungan Pemisahan `RecipeService` dari `HomePage`
Memisahkan seluruh panggilan HTTP ke dalam `RecipeService` memberikan dua keuntungan utama: (1) **reusabilitas dan pemeliharaan terpusat**, karena `HomePage`, `SearchPage`, `AddRecipePage`, dan `DetailPage` cukup memanggil method service tanpa menduplikasi URL, header, timeout, status check, maupun parsing JSON; serta (2) **kemudahan pengujian (*testability*)**, karena `http.Client` dapat diinjeksi lewat konstruktor (`RecipeService({http.Client? client})`) sehingga unit test seperti `test/recipe_service_test.dart` dapat memakai `MockClient` tanpa koneksi internet.

## Pertanyaan 4 — Mengapa Hasil POST Tidak Muncul Saat Daftar Dimuat Ulang
Endpoint `POST /recipes/add` pada `dummyjson.com` hanya **menyimulasikan** penyimpanan: server mengembalikan status `201 Created` dan objek JSON baru dengan `id: 51`, tetapi tidak benar-benar menyimpan resep tersebut ke database agar server bersama tetap bersih. Pada aplikasi nyata dengan backend sungguhan, server menyimpan data ke database sehingga `GET` berikutnya mengembalikan resep baru; atau aplikasi langsung menambahkan objek `created` hasil respons `POST` ke state daftar lokal lalu menyinkronkannya kembali saat refresh.

## Pertanyaan 5 — Fungsi `if (!mounted) return;` Setelah `await` di `AddRecipePage`
Di dalam `_save()` pada `AddRecipePage`, request `await service.addRecipe(...)` berjalan secara asinkron. Selama menunggu respons server, pengguna dapat saja menutup halaman form (misalnya menekan tombol Back) sehingga objek `State` sudah tidak terpasang lagi di widget tree (`mounted == false`). Baris `if (!mounted) return;` mencegah kode berikutnya memanggil `Navigator.pop(context, created)`, `setState(...)`, atau `ScaffoldMessenger.of(context)` menggunakan `BuildContext` yang sudah tidak aktif yang dapat menimbulkan error *lifecycle* atau *memory/state exception*.
