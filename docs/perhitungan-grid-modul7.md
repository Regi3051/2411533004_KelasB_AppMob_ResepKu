# Perhitungan Ukuran Kartu Grid — Modul 7 (Langkah C.3)

**Nama:** Regi Heksa Ananda  
**NIM:** 2411533004  

---

## Diketahui
Konfigurasi `GridView.builder` pada `_buildGrid()` di `lib/pages/home_page.dart`:
- Lebar layar perangkat: `360 dp`
- Padding kiri grid (`EdgeInsets.all(8)`): `8 dp`
- Padding kanan grid (`EdgeInsets.all(8)`): `8 dp`
- Jumlah kolom (`crossAxisCount`): `2`
- Jarak antar kolom (`crossAxisSpacing`): `8 dp`
- Rasio lebar terhadap tinggi kartu (`childAspectRatio`): `3 / 4`

---

## Langkah Perhitungan

### 1. Lebar Area Konten Grid
\[
\text{Lebar area grid} = \text{Lebar layar} - \text{Padding kiri} - \text{Padding kanan}
\]
\[
\text{Lebar area grid} = 360 - 8 - 8 = 344\text{ dp}
\]

### 2. Lebar Setiap Kartu
Karena terdapat `2` kolom, maka terdapat `2 - 1 = 1` celah (`crossAxisSpacing`) sebesar `8 dp`:
\[
\text{Lebar kartu} = \frac{\text{Lebar area grid} - (\text{Jumlah kolom} - 1) \times \text{crossAxisSpacing}}{\text{Jumlah kolom}}
\]
\[
\text{Lebar kartu} = \frac{344 - 8}{2} = \frac{336}{2} = 168\text{ dp}
\]

### 3. Tinggi Setiap Kartu
Dari rasio `childAspectRatio = lebar / tinggi = 3 / 4`:
\[
\text{Tinggi kartu} = \frac{\text{Lebar kartu}}{\text{childAspectRatio}} = \frac{168}{3 / 4} = 168 \times \frac{4}{3} = 224\text{ dp}
\]

---

## Ringkasan Hasil

| Yang dihitung | Hasil |
|---|---|
| Lebar kartu (dp) | **168 dp** |
| Tinggi kartu (dp) | **224 dp** |
