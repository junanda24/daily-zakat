/// Mesin zakat Indonesia dalam Dart murni.
///
/// Menghitung zakat maal, profesi, perdagangan, pertanian, peternakan
/// (kambing, sapi, unta), fitrah, fidyah, dan usaha unggas/perikanan —
/// tanpa network, tanpa API key, zero dependency.
///
/// Harga acuan default terverifikasi 8 Desember 2026 (emas Antam
/// Rp2.525.000/gram, beras medium I PIHPS Rp16.750/kg) dan bisa diubah
/// lewat [ZakatConfig].
///
/// ```dart
/// import 'package:daily_zakat/daily_zakat.dart';
///
/// final zakat = ZakatCalculator();
///
/// // Gaji Rp10.000.000/bulan -> zakat profesi 2,5%.
/// final profesi = zakat.profesi(penghasilanBulanan: 10000000);
/// print(profesi.wajib); // false (di bawah nisab bulanan Rp17.885.417)
///
/// // Tabungan Rp250.000.000, sudah haul -> zakat maal.
/// final maal = zakat.maal(totalHarta: 250000000, sudahHaul: true);
/// print(maal.jumlahRupiah); // 6250000
///
/// // 130 ekor unta -> 1 hiqqah + 2 bintu labun.
/// final unta = zakat.ternak(jenis: JenisTernak.unta, jumlah: 130, sudahHaul: true);
/// print(unta.hewan.map((h) => '${h.jumlah} ${h.jenis}').join(', '));
/// ```
library;

export 'src/asnaf.dart';
export 'src/calculator.dart';
export 'src/config.dart';
export 'src/fitrah.dart';
export 'src/format.dart';
export 'src/maal.dart';
export 'src/nisab.dart';
export 'src/pertanian.dart';
export 'src/result.dart';
export 'src/ternak.dart';
