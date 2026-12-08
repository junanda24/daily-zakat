import 'package:daily_zakat/daily_zakat.dart';
import 'package:test/test.dart';

void main() {
  const zakat = ZakatCalculator();

  group('zakat pertanian (gabah)', () {
    test('652 kg di bawah nisab 653 kg -> tidak wajib', () {
      final r = zakat.pertanian(hasilKg: 652, irigasiBerbiaya: false);
      expect(r.wajib, isFalse);
    });

    test('653 kg tadah hujan -> 10% = 65,3 kg = Rp1.093.775', () {
      final r = zakat.pertanian(hasilKg: 653, irigasiBerbiaya: false);
      expect(r.wajib, isTrue);
      expect(r.jumlahBarang, closeTo(65.3, 0.001));
      expect(r.satuanBarang, 'kg gabah');
      expect(r.jumlahRupiah, 1093775);
    });

    test('1.000 kg tadah hujan -> 100 kg = Rp1.675.000', () {
      final r = zakat.pertanian(hasilKg: 1000, irigasiBerbiaya: false);
      expect(r.jumlahBarang, 100);
      expect(r.jumlahRupiah, 1675000);
    });

    test('1.000 kg irigasi berbiaya -> 5% = 50 kg = Rp837.500', () {
      final r = zakat.pertanian(hasilKg: 1000, irigasiBerbiaya: true);
      expect(r.jumlahBarang, 50);
      expect(r.jumlahRupiah, 837500);
    });

    test('harga per kg bisa di-override', () {
      final r = zakat.pertanian(
        hasilKg: 1000,
        irigasiBerbiaya: false,
        hargaPerKg: 20000,
      );
      expect(r.jumlahRupiah, 2000000);
    });

    test('hasil negatif -> ArgumentError', () {
      expect(
        () => zakat.pertanian(hasilKg: -5, irigasiBerbiaya: false),
        throwsArgumentError,
      );
    });
  });

  group('zakat pertanian (beras)', () {
    test('519 kg beras di bawah nisab 520 kg -> tidak wajib', () {
      final r = zakat.pertanian(
        hasilKg: 519,
        irigasiBerbiaya: false,
        dalamBeras: true,
      );
      expect(r.wajib, isFalse);
    });

    test('520 kg beras tadah hujan -> 52 kg', () {
      final r = zakat.pertanian(
        hasilKg: 520,
        irigasiBerbiaya: false,
        dalamBeras: true,
      );
      expect(r.wajib, isTrue);
      expect(r.jumlahBarang, 52);
      expect(r.satuanBarang, 'kg beras');
    });
  });
}
