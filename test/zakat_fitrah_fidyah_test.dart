import 'package:daily_zakat/daily_zakat.dart';
import 'package:test/test.dart';

void main() {
  const zakat = ZakatCalculator();

  group('zakat fitrah', () {
    test('1 jiwa -> 2,5 kg beras = Rp41.875', () {
      final r = zakat.fitrah(jumlahJiwa: 1);
      expect(r.wajib, isTrue);
      expect(r.jumlahBarang, 2.5);
      expect(r.satuanBarang, 'kg beras');
      expect(r.jumlahRupiah, 41875);
    });

    test('keluarga 4 jiwa -> 10 kg beras = Rp167.500', () {
      final r = zakat.fitrah(jumlahJiwa: 4);
      expect(r.jumlahBarang, 10);
      expect(r.jumlahRupiah, 167500);
    });

    test('harga beras bisa di-override via config', () {
      const custom = ZakatCalculator(
        config: ZakatConfig(hargaBerasPerKg: 20000),
      );
      expect(custom.fitrah(jumlahJiwa: 1).jumlahRupiah, 50000);
    });

    test('0 jiwa -> ArgumentError', () {
      expect(() => zakat.fitrah(jumlahJiwa: 0), throwsArgumentError);
    });
  });

  group('fidyah', () {
    test('1 hari -> 0,75 kg beras = Rp12.563 (pembulatan)', () {
      final r = zakat.fidyah(jumlahHari: 1);
      expect(r.wajib, isTrue);
      expect(r.jumlahBarang, 0.75);
      expect(r.jumlahRupiah, 12563);
    });

    test('30 hari -> 22,5 kg beras = Rp376.875', () {
      final r = zakat.fidyah(jumlahHari: 30);
      expect(r.jumlahBarang, 22.5);
      expect(r.jumlahRupiah, 376875);
    });

    test('0 hari -> ArgumentError', () {
      expect(() => zakat.fidyah(jumlahHari: 0), throwsArgumentError);
    });
  });
}
