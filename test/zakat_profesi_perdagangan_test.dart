import 'package:daily_zakat/daily_zakat.dart';
import 'package:test/test.dart';

void main() {
  const zakat = ZakatCalculator();

  group('zakat profesi bulanan (metode BAZNAS)', () {
    test('gaji Rp10.000.000 di bawah nisab bulanan -> tidak wajib', () {
      final r = zakat.profesi(penghasilanBulanan: 10000000);
      expect(r.wajib, isFalse);
    });

    test('gaji Rp20.000.000 -> 2,5% = Rp500.000', () {
      final r = zakat.profesi(penghasilanBulanan: 20000000);
      expect(r.wajib, isTrue);
      expect(r.jumlahRupiah, 500000);
    });

    test('tepat di bawah nisab bulanan (Rp17.885.416) -> tidak wajib', () {
      expect(zakat.profesi(penghasilanBulanan: 17885416).wajib, isFalse);
    });

    test('di atas nisab bulanan (Rp17.885.417) -> wajib', () {
      final r = zakat.profesi(penghasilanBulanan: 17885417);
      expect(r.wajib, isTrue);
      expect(r.jumlahRupiah, 447135);
    });

    test('penghasilan negatif -> ArgumentError', () {
      expect(
        () => zakat.profesi(penghasilanBulanan: -1),
        throwsArgumentError,
      );
    });
  });

  group('zakat profesi tahunan', () {
    test('Rp250.000.000/tahun -> Rp6.250.000', () {
      final r = zakat.profesiTahunan(penghasilanTahunan: 250000000);
      expect(r.wajib, isTrue);
      expect(r.jumlahRupiah, 6250000);
    });

    test('Rp200.000.000/tahun di bawah nisab -> tidak wajib', () {
      expect(
        zakat.profesiTahunan(penghasilanTahunan: 200000000).wajib,
        isFalse,
      );
    });
  });

  group('zakat perdagangan', () {
    test('modal 200jt + laba 50jt + piutang 10jt - utang 5jt = 255jt -> Rp6.375.000', () {
      final r = zakat.perdagangan(
        modal: 200000000,
        keuntungan: 50000000,
        piutangLancar: 10000000,
        utangJatuhTempo: 5000000,
        sudahHaul: true,
      );
      expect(r.wajib, isTrue);
      expect(r.jumlahRupiah, 6375000);
      expect(r.rincian['dasar'], 255000000);
    });

    test('dasar di bawah nisab -> tidak wajib', () {
      final r = zakat.perdagangan(
        modal: 100000000,
        keuntungan: 50000000,
        piutangLancar: 10000000,
        utangJatuhTempo: 5000000,
        sudahHaul: true,
      );
      expect(r.wajib, isFalse);
    });

    test('di atas nisab tapi belum haul -> tidak wajib', () {
      final r = zakat.perdagangan(
        modal: 300000000,
        keuntungan: 0,
        sudahHaul: false,
      );
      expect(r.wajib, isFalse);
    });

    test('utang lebih besar dari aset -> dasar negatif -> tidak wajib', () {
      final r = zakat.perdagangan(
        modal: 10000000,
        keuntungan: 0,
        utangJatuhTempo: 50000000,
        sudahHaul: true,
      );
      expect(r.wajib, isFalse);
    });

    test('modal negatif -> ArgumentError', () {
      expect(
        () => zakat.perdagangan(
          modal: -1,
          keuntungan: 0,
          sudahHaul: true,
        ),
        throwsArgumentError,
      );
    });
  });
}
