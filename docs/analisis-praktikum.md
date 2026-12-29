# Analisis Praktikum Modul 6 — State Management pada Aplikasi ResepKu

**Nama:** Regi Heksa Ananda  
**NIM:** 2411533004  

---

## A. Jawaban Pertanyaan Bagian B.2 (Eksperimen State Lokal pada `RecipeTile`)

1. **Apakah ikon hati berubah? Mengapa?**  
   Ya, ikon hati pada masing-masing `RecipeTile` berubah antara `Icons.favorite_border` dan `Icons.favorite` (berwarna merah). Hal ini terjadi karena pada tahap eksperimen, `RecipeTile` diubah menjadi `StatefulWidget` yang memiliki field `_isFavorite` di dalam `_RecipeTileState`. Saat tombol ikon ditekan, `setState(() => _isFavorite = !_isFavorite)` memicu method `build()` pada `State` milik `RecipeTile` tersebut untuk dijalankan ulang dengan nilai `_isFavorite` yang baru.

2. **Apakah jumlah favorit dapat ditampilkan di AppBar `HomePage` ketika status favorit masih disimpan pada setiap `RecipeTile`? Mengapa?**  
   Tidak dapat dilakukan secara langsung. Nilai `_isFavorite` bersifat privat dan terenkapsulasi di dalam masing-masing objek `_RecipeTileState` (widget anak di dalam `ListView`). Di Flutter, aliran data bersifat satu arah dari induk ke anak; `HomePage` sebagai parent widget tidak dapat membaca atau mengumpulkan field state lokal milik setiap child `RecipeTile`.

3. **Bagaimana `DetailPage` dapat mengetahui bahwa suatu resep sudah difavoritkan ketika statusnya hanya disimpan pada `RecipeTile`?**  
   `DetailPage` tidak dapat mengetahuinya secara otomatis. Saat `RecipeTile` membuka `DetailPage` lewat `Navigator.push`, halaman detail berada pada route terpisah dan tidak memiliki akses ke `_RecipeTileState` milik tile di `HomePage`. Kalaupun statusnya dikirim sebagai argumen konstruktor, perubahan favorit yang dilakukan di `DetailPage` tetap tidak otomatis menyinkronkan ikon di `RecipeTile` maupun halaman lain tanpa pengelolaan state bersama.

---

## B. Jawaban Pertanyaan Analisis Halaman 18

1. **Keterbatasan state lokal dari eksperimen Bagian B**  
   State lokal (`setState()` di dalam `State` milik sebuah widget) hanya hidup dan dapat diakses di dalam widget itu sendiri. Ketika data yang sama—seperti daftar resep favorit—dibutuhkan oleh banyak widget dan halaman secara bersamaan (`RecipeTile` di `HomePage`, `FavoriteBadgeButton` di `AppBar`, `DetailPage`, dan `FavoritePage`), penyimpanan state secara lokal di masing-masing widget menyebabkan data tidak terpusat, tidak dapat dibaca oleh parent atau route lain, dan tidak tersinkronisasi antarhalaman. Solusinya adalah mengangkat (*lift up*) state ke level global menggunakan `ChangeNotifier` (`FavoriteProvider`) yang disediakan lewat `MultiProvider` di atas `MaterialApp`.

2. **Mengapa jumlah porsi tetap menggunakan `setState()` dan tidak dimasukkan ke Provider? (Kaitannya dengan Skenario 6 Langkah C.7)**  
   Jumlah porsi (`_servings`) merupakan *ephemeral state* (state lokal) yang hanya dibutuhkan oleh satu halaman (`DetailPage`) selama halaman tersebut dibuka dan tidak perlu dibaca oleh `HomePage`, `FavoriteBadgeButton`, maupun `FavoritePage`. Pada Skenario 6 Langkah C.7, ketika pengguna mengubah porsi menjadi `2`, kembali ke `HomePage`, lalu membuka kembali resep yang sama, jumlah porsi kembali ke nilai awal resep (`widget.recipe.servings`, misalnya `4` pada *Classic Margherita Pizza*). Hal ini terjadi karena saat `DetailPage` ditutup (`Navigator.pop`), objek `_DetailPageState` ikut dihapus dari widget tree sehingga state lokal `_servings` otomatis dibuang dan diinisialisasi ulang lewat `initState()` ketika halaman dibuka lagi—perilaku yang tepat untuk penyesuaian porsi sementara.

3. **Apa yang terjadi jika `ChangeNotifierProvider` dipindahkan ke dalam `HomePage` yang membungkus `Scaffold`?**  
   Ketika `FavoriteBadgeButton` ditekan dan `FavoritePage` dibuka melalui `Navigator.push` (atau ketika `DetailPage` dibuka dari `RecipeTile`), aplikasi akan melempar **`ProviderNotFoundException`**. Di dalam widget tree, `Navigator` yang mengelola perpindahan route berada di dalam `MaterialApp`, sedangkan `Scaffold` milik `HomePage` berada di bawah `Navigator` sebagai salah satu route. Route baru (`FavoritePage` dan `DetailPage`) didorong ke `Navigator` sebagai *sibling* dari `HomePage`, bukan sebagai keturunan (*descendant*) dari `Scaffold` `HomePage`. Akibatnya, saat `FavoritePage` atau `DetailPage` mencari `FavoriteProvider` ke atas tree dari `BuildContext`-nya, pencarian menuju ke `Navigator` dan `MaterialApp` tidak pernah melewati `HomePage`, sehingga `FavoriteProvider` tidak ditemukan. Oleh karena itu, `MultiProvider` wajib diletakkan di atas `MaterialApp` pada `main.dart`.
