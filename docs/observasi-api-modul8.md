# Observasi Respons API — Modul Praktikum 8 (Langkah A.1)

**Nama:** Regi Heksa Ananda  
**NIM:** 2411533004  
**Endpoint diamati:** `GET https://dummyjson.com/recipes?limit=2`  
**Status HTTP:** `200 OK`

---

## Tabel Pengamatan Struktur JSON

| Pertanyaan | Hasil pengamatan |
|---|---|
| Nilai `total` | `50` |
| Key yang berisi daftar resep | `recipes` (berupa array objek JSON; objek terluar memiliki key `recipes`, `total`, `skip`, `limit`) |
| Tipe nilai `rating` pada resep pertama (`int` atau `double`?) | `double` (`4.6`; resep kedua juga `4.7`. Tetap di-parse via `(json['rating'] as num? ?? 0).toDouble()` karena JSON dapat mengirim angka bulat seperti `5`) |
| Tiga key resep yang belum terdapat pada model `Recipe` Modul 7 | `instructions`, `tags`, `mealType` *(selain itu juga terdapat `userId` dan `reviewCount`)* |

## Daftar Lengkap Key Satu Objek Resep (Resep ke-1)
`id`, `name`, `ingredients`, `instructions`, `prepTimeMinutes`, `cookTimeMinutes`, `servings`, `difficulty`, `cuisine`, `caloriesPerServing`, `tags`, `userId`, `image`, `rating`, `reviewCount`, `mealType`.

## Catatan Sifat Simulasi Write (`POST`, `PUT`, `DELETE`)
`dummyjson.com` menyimulasikan operasi `POST /recipes/add`, `PUT /recipes/{id}`, dan `DELETE /recipes/{id}`: server mengembalikan respons sukses beserta data simulasi (`id: 51`, `name` baru, atau `isDeleted: true`), tetapi perubahan tidak benar-benar disimpan permanen di database server sehingga saat `GET` dilakukan kembali daftar resep tetap berisi 50 data awal.
