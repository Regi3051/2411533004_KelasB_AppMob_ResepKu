# Jawaban Pertanyaan Analisis — Modul Praktikum 9

- **NIM:** 2411533004
- **Nama:** Regi Heksa Ananda
- **Referensi:** Modul Praktikum 9 halaman 26

1. **Pengaturan disimpan dengan `SharedPreferencesAsync`, sedangkan favorit dengan SQLite. Jelaskan alasan pemilihan masing-masing.**

   `SharedPreferencesAsync` tepat untuk pengaturan seperti mode gelap, tampilan grid, dan urutan favorit karena datanya berupa pasangan *key–value* kecil dan sederhana (`bool` atau `String`) yang hanya perlu dibaca secara utuh saat aplikasi dibuka. Sebaliknya, daftar resep favorit berisi banyak baris data terstruktur (objek resep lengkap dalam JSON, waktu simpan, catatan pribadi, dan jumlah dimasak) yang membutuhkan pengurutan, pencarian berdasarkan `id`, pembaruan kolom tertentu (`note` dan `cooked_count`), penghapusan satu baris maupun seluruh baris, serta evolusi skema melalui migrasi; seluruh kebutuhan tersebut paling aman dan efisien ditangani oleh database relasional SQLite (`sqflite`).

2. **Di `SettingsProvider.setGrid`, `notifyListeners` dipanggil sebelum `await setBool`. Apa kelebihan urutan ini, dan apa risikonya jika penulisan ke penyimpanan gagal?**

   Kelebihannya adalah antarmuka terasa responsif dan instan (*optimistic UI update*) karena tampilan langsung berubah ke grid atau list tanpa menunggu operasi I/O disk selesai. Risikonya, apabila penulisan `setBool` gagal (misalnya penyimpanan penuh atau terjadi error platform), nilai di memori (`_isGrid`) dan tampilan yang dilihat pengguna tidak lagi sinkron dengan nilai sebenarnya di disk; akibatnya, saat aplikasi ditutup dan dibuka kembali, pilihan pengguna akan kembali ke nilai lama tanpa pemberitahuan kegagalan.

3. **Pada Bagian C, apa yang terjadi jika kolom `note` hanya ditambahkan di `onCreate` tanpa menaikkan `_version`? Mengapa tidak cukup meminta pengguna meng-uninstall aplikasi?**

   Jika `_version` tetap `1` dan kolom `note` hanya ditulis di `onCreate`, perangkat pengguna yang sudah memiliki file `resepku.db` versi `1` tidak akan menjalankan `onCreate` maupun `onUpgrade`. Akibatnya, kolom `note` tidak pernah dibuat pada tabel lama dan operasi membaca atau menyimpan catatan akan gagal dengan `DatabaseException` (`no such column: note`). Meminta pengguna meng-uninstall aplikasi bukanlah solusi yang layak di produksi karena seluruh data favorit lokal yang telah dikumpulkan pengguna akan terhapus permanen bersama file database lamanya.

4. **`FavoriteProvider` menerima `FavoriteStore`, bukan `FavoriteDatabase` secara langsung. Jelaskan keuntungannya dengan mengacu pada widget test di Langkah D.3.**

   Dengan bergantung pada kontrak abstrak `FavoriteStore` (*dependency injection*), `FavoriteProvider` tidak terikat langsung pada plugin native `sqflite`. Keuntungan nyatanya terlihat pada `test/widget_test.dart` (Langkah D.3): fungsi `buildApp()` dapat menyuntikkan `MemoryFavoriteStore` dari `test/fakes.dart` sebagai pengganti `FavoriteDatabase`, sehingga seluruh widget test (tampilan badge, catatan tersimpan, pengurutan favorit, penghapusan semua favorit, hingga tombol *Sudah dimasak*) berjalan cepat, terisolasi, dan deterministik tanpa memerlukan emulator Android maupun file SQLite asli.

5. **Skenario 7 tetap berjalan dalam mode pesawat. Bagian aplikasi mana yang tetap berfungsi tanpa internet, dan bagian mana yang tidak? Mengapa?**

   Bagian yang tetap berfungsi tanpa internet adalah seluruh pengaturan (`Mode gelap`, `Tampilan grid`, dan `Urutan favorit`) dari `SharedPreferencesAsync`, seluruh daftar resep favorit beserta catatan pribadi dan jumlah dimasak dari SQLite (termasuk tambah/ubah catatan, *Sudah dimasak*, urutkan, dan hapus favorit), serta halaman Detail yang dibuka dari halaman Favorit untuk informasi teks (`cuisine`, `difficulty`, porsi, total kalori, bahan, dan langkah memasak) karena objek resep lengkap sudah disimpan di kolom JSON `data`. Bagian yang tidak berfungsi adalah pemuatan 50 resep baru dari `dummyjson.com` di `HomePage`, pencarian server di `SearchPage`, pengiriman/ubah/hapus resep ke server (`POST`/`PUT`/`DELETE`), serta pengunduhan foto resep baru dari internet (foto yang belum ter-cache akan menampilkan `assets/images/placeholder.png`).
