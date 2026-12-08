# Proposal — daily_zakat: Mesin Zakat Indonesia (Dart package)

## Apa ini

`daily_zakat` — package Dart murni (zero dependency, tanpa network, tanpa API key)
yang menghitung **semua jenis zakat** menurut ketentuan yang dipakai BAZNAS dan
PMA 52/2014, lengkap dengan penjelasan berbahasa Indonesia di setiap hasil:

- **Zakat Maal** — uang/tabungan/deposito, emas (nisab 85 g), perak (595 g), 2,5%, syarat haul
- **Zakat Profesi** — metode BAZNAS: nisab bulanan = 85 g emas / 12, 2,5% saat terima gaji
- **Zakat Perdagangan** — modal + laba + piutang − utang jatuh tempo, 2,5%
- **Zakat Pertanian** — nisab 5 wasaq = 653 kg gabah / 520 kg beras (PMA 52/2014),
  10% tadah hujan / 5% irigasi berbiaya, tanpa haul
- **Zakat Peternakan** — tabel nisab bertingkat LENGKAP untuk kambing, sapi, dan
  unta sampai ratusan ekor (termasuk dekomposisi 30/40 untuk sapi dan 40/50
  untuk unta di atas 120 ekor)
- **Zakat Fitrah** — 2,5 kg beras/jiwa + ekuivalen rupiah
- **Fidyah** — 1 mud (0,75 kg beras) per hari puasa yang ditinggalkan
- **Zakat usaha unggas/perikanan** — nisab 85 g emas, 2,5%
- **Daftar 8 asnaf** penerima zakat dengan penjelasan

## Kenapa ide ini mengejutkan

Kalkulator zakat online ada banyak — tapi hampir semuanya berhenti di maal dan
profesi. **Tidak ada satu pun package Dart/Flutter yang mengimplementasikan
tabel zakat peternakan bertingkat.** Peternak kambing/sapi di desa harus
menghafal tabel 40–120–200–300 ekor dan kombinasi tabi'/musinnah; package ini
menghitungnya sampai 500+ ekor dengan algoritma dekomposisi yang terbukti
cocok dengan tabel klasik (HR Bukhari 1454). Bonus: riset menemukan dan
mengoreksi satu baris tabel yang salah salin di Wikipedia (unta 130–139 ekor)
— diverifikasi silang ke 3 sumber lain + dekomposisi hadis. Itu level ketelitian
yang tidak dimiliki kalkulator web mana pun.

## Kenapa bentuk output ini (Dart package, bukan web app)

- Rotasi program: Flutter/Dart package terakhir 2026-11-15 (sudah hampir sebulan).
- Zakat adalah **logika murni** — paling tepat jadi library yang bisa dipakai
  ulang oleh aplikasi apa pun (Flutter, server Dart, CLI), bukan satu layar web.
- Zero dependency + offline = bisa dipakai di aplikasi masjid/pesantren tanpa
  internet. Cocok dengan misi "mempermudah hidup orang banyak".
- API yang enak dipakai adalah inti value-nya; web app hanya akan jadi kulit
  tipis di atas fungsi yang sama.

## Kenapa tanpa backend

Semua aturan zakat bersifat deterministik dan statis (tabel + tarif + nisab).
Tidak ada data yang berubah per detik — harga acuan (emas, beras) hanya
default yang bisa di-override lewat `ZakatConfig`. Backend hanya akan menambah
biaya dan titik gagal tanpa menambah nilai.

## Harga acuan default (terverifikasi, bisa di-override)

| Acuan | Nilai default | Sumber |
|---|---|---|
| Emas Antam | Rp 2.525.000/gram | Logam Mulia, 8 Des 2026 |
| Beras medium I | Rp 16.750/kg | PIHPS Bank Indonesia, 8 Des 2026 |
| Nisab emas | 85 gram | BAZNAS / jumhur ulama |
| Nisab perak | 595 gram | jumhur ulama |
| Nisab pertanian | 653 kg gabah / 520 kg beras | PMA 52/2014 Pasal 14 |

## Yang sengaja TIDAK dibuat

- Tidak ada harga emas live (butuh API berbayar) — pengguna memasukkan harga
  sendiri lewat `ZakatConfig`, atau aplikasi pemakai yang mengambilnya.
- Tidak ada fitur pembayaran/penyaluran zakat (di luar scope library hitung).
- Tidak ada pendapat mazhab Hanafi untuk pertanian (tanpa nisab) — default
  mengikuti jumhur + PMA; pengguna bisa menghitung manual dari hasil panen
  karena tarifnya tetap 5%/10%.

## IP check

Semua konten original (rumus + tabel fiqih yang merupakan pengetahuan umum
keagamaan, bukan karya berhak cipta). Tidak ada aset pihak ketiga.

## Anti-AI-slop

Copy berbahasa Indonesia natural, istilah fiqih ditulis dengan ejaan yang
dipakai BAZNAS (nisab, haul, tabi', musinnah, bintu labun, hiqqah). Tidak ada
kalimat generik "di era digital ini...".
