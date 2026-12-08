# daily_zakat — Mesin Zakat Indonesia

Package Dart murni untuk menghitung **semua jenis zakat** menurut ketentuan
yang dipakai BAZNAS dan PMA 52/2014. Zero dependency, tanpa network, tanpa
API key — bisa dipakai di aplikasi Flutter, server Dart, maupun CLI.

> **Daily project #55 — 9 Desember 2026.** Repo: `junanda24/daily-zakat`.

## Kenapa package ini ada

Kalkulator zakat online ada banyak, tapi hampir semuanya berhenti di zakat
maal dan profesi. **Tidak ada package Dart/Flutter yang mengimplementasikan
tabel zakat peternakan bertingkat** — padahal peternak kambing/sapi di desa
harus menghafal tabel 40–120–200–300 ekor dan kombinasi tabi'/musinnah.
Package ini menghitungnya sampai ratusan ekor, lengkap dengan penjelasan
berbahasa Indonesia di setiap hasil.

Bonus riset: tabel unta 130–139 ekor yang beredar di Wikipedia ternyata
**salah salin** ("1 hiqqah + 1 bintu labun" — hanya menutup 90 ekor).
Tiga sumber independen (ilmiyyah.com, Ruangguru, Aswaja NU Center Jatim)
dan dekomposisi hadis (HR Bukhari 1454: "setiap 40 → bintu labun, setiap
50 → hiqqah") sepakat yang benar adalah **1 hiqqah + 2 bintu labun**.
Package ini memakai yang benar — dan mengujinya.

## Yang dihitung

| Jenis | Aturan |
|---|---|
| **Maal** (uang/tabungan/deposito) | Nisab 85 g emas, haul 1 tahun, 2,5% |
| **Emas** | Nisab 85 g, 2,5% (hasil dalam gram + rupiah) |
| **Perak** | Nisab 595 g, 2,5% (harga perak diisi eksplisit) |
| **Profesi** | Metode BAZNAS: nisab bulanan = 85 g emas / 12, 2,5% saat terima gaji; ada varian tahunan |
| **Perdagangan** | Modal + laba + piutang − utang jatuh tempo, nisab emas, 2,5% |
| **Pertanian** | Nisab 5 wasaq = 653 kg gabah / 520 kg beras (PMA 52/2014); 10% tadah hujan, 5% irigasi berbiaya; tanpa haul |
| **Peternakan** | Kambing (40–1000+ ekor), sapi (30–200+ ekor, tabi'/musinnah), unta (5–250+ ekor, bintu labun/hiqqah) |
| **Fitrah** | 2,5 kg beras/jiwa + ekuivalen rupiah |
| **Fidyah** | 1 mud (0,75 kg beras) per hari puasa tertinggal |
| **Unggas/perikanan** | Nisab 85 g emas, 2,5% (dihitung dari nilai usaha) |

Plus: daftar **8 asnaf** penerima zakat dengan penjelasan.

## Harga acuan default (terverifikasi, bisa di-override)

| Acuan | Default | Sumber |
|---|---|---|
| Emas Antam | Rp2.525.000/gram | Butik Logam Mulia, 8 Des 2026 |
| Beras medium I | Rp16.750/kg | PIHPS Bank Indonesia, 8 Des 2026 |
| Nisab emas | 85 gram | BAZNAS / jumhur ulama |
| Nisab perak | 595 gram | jumhur ulama |

Harga pasar berubah setiap hari — aplikasi pemakai sebaiknya mengisi harga
terbaru lewat `ZakatConfig`. Harga perak sengaja **tidak** punya default:
tidak ada harga acuan terverifikasi saat package dibuat, jadi harus diisi
eksplisit.

## Cara pakai

```dart
import 'package:daily_zakat/daily_zakat.dart';

final zakat = ZakatCalculator();

// Tabungan Rp250.000.000, sudah haul -> zakat maal 2,5%.
final maal = zakat.maal(totalHarta: 250000000, sudahHaul: true);
print(maal.wajib);        // true
print(maal.jumlahRupiah); // 6250000
print(maal.penjelasan);   // "Harta Rp250.000.000 sudah mencapai nisab ..."

// Gaji Rp20.000.000/bulan -> zakat profesi.
final profesi = zakat.profesi(penghasilanBulanan: 20000000);
print(profesi.jumlahRupiah); // 500000

// 130 ekor unta -> 1 hiqqah + 2 bintu labun.
final unta = zakat.ternak(
  jenis: JenisTernak.unta,
  jumlah: 130,
  sudahHaul: true,
);
print(unta.hewan.map((h) => h.toString()).join(' + '));
// "2 bintu labun + 1 hiqqah"

// Panen 1.000 kg gabah, tadah hujan -> 100 kg.
final tani = zakat.pertanian(hasilKg: 1000, irigasiBerbiaya: false);
print(tani.jumlahBarang); // 100.0 (kg gabah)

// Fitrah keluarga 4 jiwa -> 10 kg beras (Rp167.500).
final fitrah = zakat.fitrah(jumlahJiwa: 4);
print(fitrah.jumlahRupiah); // 167500

// Harga emas sendiri (mis. aplikasi mengambil harga live).
final custom = ZakatCalculator(
  config: ZakatConfig(hargaEmasPerGram: 2600000),
);
```

Install (belum publish ke pub.dev — pakai git dependency):

```yaml
dependencies:
  daily_zakat:
    git:
      url: https://github.com/junanda24/daily-zakat.git
```

## Cara menjalankan dari source

```bash
dart pub get
dart test          # 92 test, semua hijau
dart analyze       # tanpa issue
dart run example/main.dart   # demo CLI semua jenis zakat
dart pub publish --dry-run   # siap publish
```

## Aturan dekomposisi ternak (sapi ≥ 130, unta ≥ 121)

Di atas tabel klasik, zakat dihitung dengan mencari kombinasi (a, b) yang
memaksimalkan `kecil·a + besar·b ≤ jumlah` — sapi: 30 (tabi') / 40
(musinnah); unta: 40 (bintu labun) / 50 (hiqqah). Bila seri, dipilih yang
lebih banyak hewan tuanya (musinnah/hiqqah), sesuai urutan tabel klasik
("3 musinnah atau 4 tabi'" untuk 120 sapi; "4 hiqqah atau 5 bintu labun"
untuk 200 unta). Algoritma ini mereproduksi persis seluruh tabel klasik
30–129 ekor sapi — dibuktikan oleh test.

## Yang sengaja tidak dibuat

- **Harga emas live** — butuh API berbayar; pemakai mengisi harga sendiri
  lewat `ZakatConfig`.
- **Pembayaran/penyaluran zakat** — ini library hitung, bukan dompet.
- **Pendapat Hanafi untuk pertanian (tanpa nisab)** — default mengikuti
  jumhur + PMA 52/2014; tarif 5%/10% tetap sama, jadi pemakai bisa
  menghitung manual dari hasil panen bila mengikuti pendapat itu.
- **Nisab emas 77,5 gram** (sebagian referensi NU) — default 85 gram
  (BAZNAS), tapi bisa diubah: `ZakatConfig(nisabEmasGram: 77.5)`.

## Struktur folder

```
lib/
  daily_zakat.dart        # barrel export
  src/
    config.dart           # ZakatConfig + harga acuan default
    nisab.dart            # konstanta nisab + helper nisab rupiah
    result.dart           # ZakatResult, HewanZakat
    format.dart           # formatRupiah(), formatKg()
    asnaf.dart            # 8 asnaf
    maal.dart             # maal, emas, perak, profesi, perdagangan, unggas/ikan
    pertanian.dart        # pertanian
    ternak.dart           # kambing, sapi, unta + dekomposisi
    fitrah.dart           # fitrah, fidyah
    calculator.dart       # ZakatCalculator (facade)
test/                     # 92 test (6 file)
example/main.dart         # demo CLI
openspec/changes/2026-12-09-zakat/   # proposal, spec, design, tasks
```

## Referensi

- PMA Nomor 52 Tahun 2014 tentang Syarat dan Tata Cara Penghitungan Zakat
  Mal dan Zakat Fitrah (nisab pertanian 653 kg gabah).
- BAZNAS (tabel zakat peternakan & profesi; nisab emas 85 g).
- HR Bukhari 1454 (kitab Abu Bakar tentang nisab unta).
- Harga emas: Logam Mulia Antam, 8 Des 2026 (Rp2.525.000/g).
- Harga beras: PIHPS Bank Indonesia, 8 Des 2026 (medium I Rp16.750/kg).

## Lisensi

MIT — lihat `LICENSE`.
