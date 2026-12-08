// Demo CLI: satu skenario nyata untuk setiap jenis zakat.
//
// Jalankan dengan: `dart run example/main.dart`
import 'package:daily_zakat/daily_zakat.dart';

void main() {
  final zakat = ZakatCalculator();

  print('=== daily_zakat — contoh perhitungan ===');
  print('Harga acuan: emas Rp2.525.000/g, beras Rp16.750/kg (8 Des 2026)');
  print('Nisab emas: ${formatRupiah(nisabEmasRupiah(const ZakatConfig()))}');
  print('');

  final maal = zakat.maal(totalHarta: 250000000, sudahHaul: true);
  print('MAAL — tabungan Rp250.000.000, sudah haul');
  print('  ${maal.penjelasan}');
  print('');

  final profesi = zakat.profesi(penghasilanBulanan: 20000000);
  print('PROFESI — gaji Rp20.000.000/bulan');
  print('  ${profesi.penjelasan}');
  print('');

  final dagang = zakat.perdagangan(
    modal: 200000000,
    keuntungan: 50000000,
    piutangLancar: 10000000,
    utangJatuhTempo: 5000000,
    sudahHaul: true,
  );
  print('PERDAGANGAN — modal 200jt + laba 50jt + piutang 10jt − utang 5jt');
  print('  ${dagang.penjelasan}');
  print('');

  final tani = zakat.pertanian(hasilKg: 1000, irigasiBerbiaya: false);
  print('PERTANIAN — panen 1.000 kg gabah, tadah hujan');
  print('  ${tani.penjelasan}');
  print('');

  final kambing = zakat.ternak(
    jenis: JenisTernak.kambing,
    jumlah: 45,
    sudahHaul: true,
  );
  print('TERNAK — 45 ekor kambing');
  print('  ${kambing.penjelasan}');
  final sapi = zakat.ternak(jenis: JenisTernak.sapi, jumlah: 75, sudahHaul: true);
  print('TERNAK — 75 ekor sapi');
  print('  ${sapi.penjelasan}');
  final unta = zakat.ternak(jenis: JenisTernak.unta, jumlah: 130, sudahHaul: true);
  print('TERNAK — 130 ekor unta');
  print('  ${unta.penjelasan}');
  print('');

  final fitrah = zakat.fitrah(jumlahJiwa: 4);
  print('FITRAH — keluarga 4 jiwa');
  print('  ${fitrah.penjelasan}');
  final fidyah = zakat.fidyah(jumlahHari: 7);
  print('FIDYAH — 7 hari puasa tertinggal');
  print('  ${fidyah.penjelasan}');
  print('');

  print('Penerima zakat (8 asnaf): '
      '${delapanAsnaf.map((a) => a.nama).join(', ')}.');
}
