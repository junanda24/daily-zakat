import 'package:daily_zakat/daily_zakat.dart';
import 'package:test/test.dart';

void main() {
  const zakat = ZakatCalculator();

  group('zakat maal (uang/tabungan)', () {
    test('Rp250.000.000 sudah haul -> 2,5% = Rp6.250.000', () {
      final r = zakat.maal(totalHarta: 250000000, sudahHaul: true);
      expect(r.wajib, isTrue);
      expect(r.jumlahRupiah, 6250000);
    });

    test('tepat di nisab Rp214.625.000 -> wajib, Rp5.365.625', () {
      final r = zakat.maal(totalHarta: 214625000, sudahHaul: true);
      expect(r.wajib, isTrue);
      expect(r.jumlahRupiah, 5365625);
    });

    test('Rp1 di bawah nisab -> tidak wajib', () {
      final r = zakat.maal(totalHarta: 214624999, sudahHaul: true);
      expect(r.wajib, isFalse);
      expect(r.jumlahRupiah, 0);
    });

    test('di atas nisab tapi belum haul -> tidak wajib', () {
      final r = zakat.maal(totalHarta: 300000000, sudahHaul: false);
      expect(r.wajib, isFalse);
    });

    test('harta negatif -> ArgumentError', () {
      expect(
        () => zakat.maal(totalHarta: -1000, sudahHaul: true),
        throwsArgumentError,
      );
    });
  });

  group('zakat emas', () {
    test('100 gram sudah haul -> 2,5 gram = Rp6.312.500', () {
      final r = zakat.emas(gram: 100, sudahHaul: true);
      expect(r.wajib, isTrue);
      expect(r.jumlahBarang, 2.5);
      expect(r.satuanBarang, 'gram emas');
      expect(r.jumlahRupiah, 6312500);
    });

    test('tepat 85 gram -> wajib', () {
      expect(zakat.emas(gram: 85, sudahHaul: true).wajib, isTrue);
    });

    test('84,9 gram -> tidak wajib', () {
      expect(zakat.emas(gram: 84.9, sudahHaul: true).wajib, isFalse);
    });

    test('100 gram belum haul -> tidak wajib', () {
      expect(zakat.emas(gram: 100, sudahHaul: false).wajib, isFalse);
    });
  });

  group('zakat perak', () {
    test('600 gram @ Rp40.000 sudah haul -> 15 gram = Rp600.000', () {
      final r = zakat.perak(
        gram: 600,
        hargaPerakPerGram: 40000,
        sudahHaul: true,
      );
      expect(r.wajib, isTrue);
      expect(r.jumlahBarang, 15);
      expect(r.jumlahRupiah, 600000);
    });

    test('594 gram -> tidak wajib', () {
      final r = zakat.perak(
        gram: 594,
        hargaPerakPerGram: 40000,
        sudahHaul: true,
      );
      expect(r.wajib, isFalse);
    });

    test('harga perak 0 -> ArgumentError', () {
      expect(
        () => zakat.perak(gram: 600, hargaPerakPerGram: 0, sudahHaul: true),
        throwsArgumentError,
      );
    });
  });

  group('zakat usaha unggas/ikan', () {
    test('nilai usaha Rp250.000.000 sudah haul -> Rp6.250.000', () {
      final r = zakat.unggasIkan(nilaiUsaha: 250000000, sudahHaul: true);
      expect(r.wajib, isTrue);
      expect(r.jumlahRupiah, 6250000);
    });

    test('di bawah nisab 85 gram emas -> tidak wajib', () {
      expect(
        zakat.unggasIkan(nilaiUsaha: 100000000, sudahHaul: true).wajib,
        isFalse,
      );
    });
  });
}
