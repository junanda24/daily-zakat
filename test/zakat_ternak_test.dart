import 'package:daily_zakat/daily_zakat.dart';
import 'package:test/test.dart';

void main() {
  const zakat = ZakatCalculator();

  /// Helper: ambil jumlah ekor [jenis] dari hasil ternak.
  int ekor(ZakatResult r, String jenis) {
    final h = r.hewan.where((e) => e.jenis == jenis);
    return h.isEmpty ? 0 : h.first.jumlah;
  }

  group('kambing/domba', () {
    test('39 ekor -> tidak wajib', () {
      expect(
        zakat.ternak(jenis: JenisTernak.kambing, jumlah: 39, sudahHaul: true)
            .wajib,
        isFalse,
      );
    });

    test('40-120 ekor -> 1 ekor', () {
      for (final n in [40, 100, 120]) {
        final r = zakat.ternak(
          jenis: JenisTernak.kambing,
          jumlah: n,
          sudahHaul: true,
        );
        expect(r.wajib, isTrue, reason: '$n ekor');
        expect(ekor(r, 'kambing'), 1, reason: '$n ekor');
      }
    });

    test('121-200 ekor -> 2 ekor', () {
      for (final n in [121, 200]) {
        final r = zakat.ternak(
          jenis: JenisTernak.kambing,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'kambing'), 2, reason: '$n ekor');
      }
    });

    test('201-300 ekor -> 3 ekor', () {
      for (final n in [201, 300]) {
        final r = zakat.ternak(
          jenis: JenisTernak.kambing,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'kambing'), 3, reason: '$n ekor');
      }
    });

    test('di atas 300: +1 per 100 ekor', () {
      final kasus = {301: 4, 400: 4, 401: 5, 500: 5, 550: 6, 1000: 10};
      for (final e in kasus.entries) {
        final r = zakat.ternak(
          jenis: JenisTernak.kambing,
          jumlah: e.key,
          sudahHaul: true,
        );
        expect(ekor(r, 'kambing'), e.value, reason: '${e.key} ekor');
      }
    });
  });

  group('sapi/kerbau — tabel klasik 30-129', () {
    test('29 ekor -> tidak wajib', () {
      expect(
        zakat.ternak(jenis: JenisTernak.sapi, jumlah: 29, sudahHaul: true)
            .wajib,
        isFalse,
      );
    });

    test('30-39 -> 1 tabi', () {
      for (final n in [30, 39]) {
        final r = zakat.ternak(
          jenis: JenisTernak.sapi,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, "tabi'"), 1, reason: '$n ekor');
        expect(ekor(r, 'musinnah'), 0, reason: '$n ekor');
      }
    });

    test('40-59 -> 1 musinnah', () {
      for (final n in [40, 59]) {
        final r = zakat.ternak(
          jenis: JenisTernak.sapi,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'musinnah'), 1, reason: '$n ekor');
        expect(ekor(r, "tabi'"), 0, reason: '$n ekor');
      }
    });

    test('60-69 -> 2 tabi', () {
      for (final n in [60, 69]) {
        final r = zakat.ternak(
          jenis: JenisTernak.sapi,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, "tabi'"), 2, reason: '$n ekor');
      }
    });

    test('70-79 -> 1 musinnah + 1 tabi', () {
      for (final n in [70, 79]) {
        final r = zakat.ternak(
          jenis: JenisTernak.sapi,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'musinnah'), 1, reason: '$n ekor');
        expect(ekor(r, "tabi'"), 1, reason: '$n ekor');
      }
    });

    test('80-89 -> 2 musinnah', () {
      for (final n in [80, 89]) {
        final r = zakat.ternak(
          jenis: JenisTernak.sapi,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'musinnah'), 2, reason: '$n ekor');
      }
    });

    test('90-99 -> 3 tabi', () {
      for (final n in [90, 99]) {
        final r = zakat.ternak(
          jenis: JenisTernak.sapi,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, "tabi'"), 3, reason: '$n ekor');
      }
    });

    test('100-109 -> 2 tabi + 1 musinnah', () {
      for (final n in [100, 109]) {
        final r = zakat.ternak(
          jenis: JenisTernak.sapi,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, "tabi'"), 2, reason: '$n ekor');
        expect(ekor(r, 'musinnah'), 1, reason: '$n ekor');
      }
    });

    test('110-119 -> 2 musinnah + 1 tabi', () {
      for (final n in [110, 119]) {
        final r = zakat.ternak(
          jenis: JenisTernak.sapi,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'musinnah'), 2, reason: '$n ekor');
        expect(ekor(r, "tabi'"), 1, reason: '$n ekor');
      }
    });

    test('120-129 -> 3 musinnah (alternatif 4 tabi juga sah)', () {
      for (final n in [120, 129]) {
        final r = zakat.ternak(
          jenis: JenisTernak.sapi,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'musinnah'), 3, reason: '$n ekor');
      }
    });
  });

  group('sapi/kerbau — dekomposisi di atas 130', () {
    test('130 -> 3 tabi + 1 musinnah', () {
      final r = zakat.ternak(
        jenis: JenisTernak.sapi,
        jumlah: 130,
        sudahHaul: true,
      );
      expect(ekor(r, "tabi'"), 3);
      expect(ekor(r, 'musinnah'), 1);
    });

    test('150 -> 1 tabi + 3 musinnah', () {
      final r = zakat.ternak(
        jenis: JenisTernak.sapi,
        jumlah: 150,
        sudahHaul: true,
      );
      expect(ekor(r, "tabi'"), 1);
      expect(ekor(r, 'musinnah'), 3);
    });

    test('160 -> 4 musinnah', () {
      final r = zakat.ternak(
        jenis: JenisTernak.sapi,
        jumlah: 160,
        sudahHaul: true,
      );
      expect(ekor(r, 'musinnah'), 4);
    });

    test('200 -> 5 musinnah', () {
      final r = zakat.ternak(
        jenis: JenisTernak.sapi,
        jumlah: 200,
        sudahHaul: true,
      );
      expect(ekor(r, 'musinnah'), 5);
    });
  });

  group('unta — tabel kitab Abu Bakar (HR Bukhari 1454)', () {
    test('4 ekor -> tidak wajib', () {
      expect(
        zakat.ternak(jenis: JenisTernak.unta, jumlah: 4, sudahHaul: true)
            .wajib,
        isFalse,
      );
    });

    test('5-24 ekor -> 1-4 ekor kambing', () {
      final kasus = {5: 1, 9: 1, 10: 2, 14: 2, 15: 3, 19: 3, 20: 4, 24: 4};
      for (final e in kasus.entries) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: e.key,
          sudahHaul: true,
        );
        expect(ekor(r, 'kambing'), e.value, reason: '${e.key} ekor');
      }
    });

    test('25-35 -> 1 bintu makhad', () {
      for (final n in [25, 35]) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'bintu makhad'), 1, reason: '$n ekor');
      }
    });

    test('36-45 -> 1 bintu labun', () {
      for (final n in [36, 45]) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'bintu labun'), 1, reason: '$n ekor');
      }
    });

    test('46-60 -> 1 hiqqah', () {
      for (final n in [46, 60]) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'hiqqah'), 1, reason: '$n ekor');
      }
    });

    test('61-75 -> 1 jadzaah', () {
      for (final n in [61, 75]) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, "jadza'ah"), 1, reason: '$n ekor');
      }
    });

    test('76-90 -> 2 bintu labun', () {
      for (final n in [76, 90]) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'bintu labun'), 2, reason: '$n ekor');
      }
    });

    test('91-120 -> 2 hiqqah', () {
      for (final n in [91, 120]) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'hiqqah'), 2, reason: '$n ekor');
      }
    });
  });

  group('unta — dekomposisi di atas 120', () {
    test('121-129 -> 3 bintu labun', () {
      for (final n in [121, 129]) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'bintu labun'), 3, reason: '$n ekor');
      }
    });

    test('130-139 -> 1 hiqqah + 2 bintu labun (koreksi Wikipedia)', () {
      for (final n in [130, 139]) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'hiqqah'), 1, reason: '$n ekor');
        expect(ekor(r, 'bintu labun'), 2, reason: '$n ekor');
      }
    });

    test('140-149 -> 2 hiqqah + 1 bintu labun', () {
      for (final n in [140, 149]) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'hiqqah'), 2, reason: '$n ekor');
        expect(ekor(r, 'bintu labun'), 1, reason: '$n ekor');
      }
    });

    test('150-159 -> 3 hiqqah', () {
      for (final n in [150, 159]) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'hiqqah'), 3, reason: '$n ekor');
      }
    });

    test('160-169 -> 4 bintu labun', () {
      for (final n in [160, 169]) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'bintu labun'), 4, reason: '$n ekor');
      }
    });

    test('170-179 -> 3 bintu labun + 1 hiqqah', () {
      final r = zakat.ternak(
        jenis: JenisTernak.unta,
        jumlah: 170,
        sudahHaul: true,
      );
      expect(ekor(r, 'bintu labun'), 3);
      expect(ekor(r, 'hiqqah'), 1);
    });

    test('180-189 -> 2 bintu labun + 2 hiqqah', () {
      final r = zakat.ternak(
        jenis: JenisTernak.unta,
        jumlah: 180,
        sudahHaul: true,
      );
      expect(ekor(r, 'bintu labun'), 2);
      expect(ekor(r, 'hiqqah'), 2);
    });

    test('190-199 -> 1 bintu labun + 3 hiqqah', () {
      final r = zakat.ternak(
        jenis: JenisTernak.unta,
        jumlah: 190,
        sudahHaul: true,
      );
      expect(ekor(r, 'bintu labun'), 1);
      expect(ekor(r, 'hiqqah'), 3);
    });

    test('200-209 -> 4 hiqqah (alternatif 5 bintu labun juga sah)', () {
      for (final n in [200, 209]) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: n,
          sudahHaul: true,
        );
        expect(ekor(r, 'hiqqah'), 4, reason: '$n ekor');
      }
    });

    test('210-239 mengikuti pola kelipatan 10', () {
      final kasus = {
        210: (4, 1),
        220: (3, 2),
        230: (2, 3),
      };
      for (final e in kasus.entries) {
        final r = zakat.ternak(
          jenis: JenisTernak.unta,
          jumlah: e.key,
          sudahHaul: true,
        );
        expect(ekor(r, 'bintu labun'), e.value.$1, reason: '${e.key} ekor');
        expect(ekor(r, 'hiqqah'), e.value.$2, reason: '${e.key} ekor');
      }
    });

    test('240 -> 1 bintu labun + 4 hiqqah; 250 -> 5 hiqqah', () {
      final r240 = zakat.ternak(
        jenis: JenisTernak.unta,
        jumlah: 240,
        sudahHaul: true,
      );
      expect(ekor(r240, 'bintu labun'), 1);
      expect(ekor(r240, 'hiqqah'), 4);
      final r250 = zakat.ternak(
        jenis: JenisTernak.unta,
        jumlah: 250,
        sudahHaul: true,
      );
      expect(ekor(r250, 'hiqqah'), 5);
    });
  });

  group('syarat umum ternak', () {
    test('sudah nisab tapi belum haul -> tidak wajib', () {
      final r = zakat.ternak(
        jenis: JenisTernak.kambing,
        jumlah: 50,
        sudahHaul: false,
      );
      expect(r.wajib, isFalse);
    });

    test('ternak kandang (diperdagangkan) -> diarahkan ke zakat perdagangan', () {
      final r = zakat.ternak(
        jenis: JenisTernak.sapi,
        jumlah: 50,
        sudahHaul: true,
        digembalakan: false,
      );
      expect(r.wajib, isFalse);
      expect(r.penjelasan, contains('perdagangan'));
    });

    test('jumlah negatif -> ArgumentError', () {
      expect(
        () => zakat.ternak(
          jenis: JenisTernak.kambing,
          jumlah: -1,
          sudahHaul: true,
        ),
        throwsArgumentError,
      );
    });

    test('penjelasan menyebut jumlah dan jenis hewan', () {
      final r = zakat.ternak(
        jenis: JenisTernak.unta,
        jumlah: 130,
        sudahHaul: true,
      );
      expect(r.penjelasan, contains('130 ekor unta'));
      expect(r.jumlahBarang, 3);
      expect(r.satuanBarang, 'ekor');
    });
  });
}
