# Pertanyaan Analisis — Modul Praktikum 7 (ResepKu)

**Nama:** Regi Heksa Ananda  
**NIM:** 2411533004  

---

## Pertanyaan 1 — Sinkronisasi Status Favorit antara `RecipeGridCard` dan `RecipeTile`
Status favorit tetap sama ketika tampilan berganti dari mode grid ke list karena keduanya tidak menyimpan status favorit secara lokal di dalam widget masing-masing. Baik `RecipeGridCard` maupun `RecipeTile` membaca status favorit dari sumber kebenaran tunggal (*single source of truth*), yaitu `FavoriteProvider` yang dipasang di atas `MaterialApp` melalui `MultiProvider` sejak Modul 6, menggunakan `context.watch<FavoriteProvider>().isFavorite(recipe)` dan mengubahnya via `context.read<FavoriteProvider>().toggle(recipe)`. Pencocokan juga dilakukan berdasarkan `recipe.id`, sehingga saat `_isGrid` berubah dan widget tree mengganti `RecipeGridCard` dengan `RecipeTile`, widget baru langsung membaca daftar `_items` yang sama dari `FavoriteProvider`.

## Pertanyaan 2 — Dampak Menghapus `if (loadingProgress == null) return child;` di `loadingBuilder`
Jika baris `if (loadingProgress == null) return child;` dihapus, maka foto resep yang sudah selesai diunduh tidak akan pernah ditampilkan ke layar. Hal ini terjadi karena Flutter memanggil `loadingBuilder` baik selama proses pengunduhan (`loadingProgress` berisi objek `ImageChunkEvent`) maupun ketika pengunduhan telah selesai (`loadingProgress` bernilai `null`). Tanpa kondisi tersebut, callback `loadingBuilder` akan selalu mengembalikan widget loading (`ColoredBox` abu-abu dengan ikon `Icons.restaurant_menu`), sehingga tampilan berhenti selamanya pada *loading state*.

## Pertanyaan 3 — Perhitungan Pixel Decode dengan dan Tanpa `cacheWidth: 168`
Untuk foto asli berukuran `1200 × 800` pixel, decode **tanpa `cacheWidth`** menghasilkan `1200 × 800 = 960.000` pixel di memori per gambar. Dengan **`cacheWidth: 168`**, Flutter membatasi lebar bitmap hasil decode menjadi `168` pixel sambil mempertahankan rasio aspek asli (`1200 / 800 = 3 / 2`), sehingga tingginya menjadi `168 × (800 / 1200) = 112` pixel dan totalnya hanya `168 × 112 = 18.816` pixel (sekitar 51× lebih kecil). Ketika data berkembang menjadi 50 resep pada Modul 8, tanpa `cacheWidth` memori harus menampung sekitar `50 × 960.000 = 48.000.000` pixel (~183 MB pada RGBA 4 byte/pixel), sedangkan dengan `cacheWidth: 168` hanya sekitar `50 × 18.816 = 940.800` pixel (~3,6 MB). Perlu dicatat bahwa `cacheWidth` hanya membatasi ukuran bitmap saat di-decode di memori, bukan mengubah ukuran file asli yang diunduh dari server.

## Pertanyaan 4 — Penggunaan `Image.asset` untuk Logo dan `Image.network` untuk Foto Resep
Logo ResepKu lebih tepat disimpan sebagai asset lokal (`Image.asset`) karena bersifat statis, berukuran kecil, jarang berubah, dan harus tampil seketika di `AppBar` sejak aplikasi dibuka—termasuk saat perangkat sedang offline tanpa delay jaringan maupun risiko gagal muat. Sebaliknya, foto resep tidak seharusnya dimasukkan ke folder `assets/` karena jumlahnya dapat terus bertambah (misalnya 30–50+ resep dari API pada Modul 8), berukuran jauh lebih besar sehingga akan membengkakkan ukuran APK/installer, serta bersifat dinamis dari server sehingga perlu dikelola menggunakan `Image.network` lengkap dengan *loading* dan *error state* (fallback `assets/images/placeholder.png`).
