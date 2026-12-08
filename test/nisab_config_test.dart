import 'package:daily_zakat/daily_zakat.dart';
import 'package:test/test.dart';

void main() {
  group('nisab', () {
    test('nisab emas default = 85 g x Rp2.525.000 = Rp214.625.000', () {
      expect(nisabEmasRupiah(const ZakatConfig()), 214625000);
    });

    test('nisab emas mengikuti harga emas di config', () {
      const config = ZakatConfig(hargaEmasPerGram: 3000000);
      expect(nisabEmasRupiah(config), 255000000);
    });

    test('nisab emas 77,5 g (pendapat sebagian referensi NU) bisa diatur', () {
      const config = ZakatConfig(nisabEmasGram: 77.5);
      expect(nisabEmasRupiah(config), 77.5 * 2525000);
    });

    test('nisab profesi bulanan = nisab tahunan / 12', () {
      final bulanan = nisabProfesiBulananRupiah(const ZakatConfig());
      expect(bulanan, closeTo(17885416.67, 0.01));
    });

    test('nisab perak = 595 g x harga perak', () {
      expect(nisabPerakRupiah(const ZakatConfig(), 40000), 23800000);
    });

    test('nisab perak menolak harga <= 0', () {
      expect(
        () => nisabPerakRupiah(const ZakatConfig(), 0),
        throwsArgumentError,
      );
    });
  });

  group('format', () {
    test('formatRupiah mengelompokkan ribuan dengan titik', () {
      expect(formatRupiah(214625000), 'Rp214.625.000');
      expect(formatRupiah(1500), 'Rp1.500');
      expect(formatRupiah(0), 'Rp0');
    });

    test('formatKg memakai koma desimal ala Indonesia', () {
      expect(formatKg(2.5), '2,5 kg');
      expect(formatKg(10), '10 kg');
      expect(formatKg(65.3), '65,3 kg');
    });
  });

  group('asnaf', () {
    test('ada 8 asnaf dengan nama yang benar', () {
      expect(delapanAsnaf.length, 8);
      final nama = delapanAsnaf.map((a) => a.nama).toList();
      expect(
        nama,
        [
          'Fakir',
          'Miskin',
          'Amil',
          'Muallaf',
          'Riqab',
          'Gharimin',
          'Fisabilillah',
          'Ibnu Sabil',
        ],
      );
      for (final a in delapanAsnaf) {
        expect(a.penjelasan, isNotEmpty);
      }
    });
  });
}
