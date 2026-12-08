# Tasks — daily_zakat

- [x] Explore: riset aturan zakat (BAZNAS, PMA 52/2014, Wikipedia zakat hewan
      ternak), harga emas Antam 8 Des 2026, harga beras PIHPS 8 Des 2026,
      verifikasi silang tabel unta 130–139, cek nama `daily_zakat` di pub.dev
- [x] Propose: proposal.md, specs/daily-zakat/spec.md, design.md, tasks.md
- [ ] Apply 1: scaffolding — pubspec.yaml, analysis_options.yaml, LICENSE (MIT),
      CHANGELOG.md, lib/daily_zakat.dart + lib/src/{config,nisab,result,format,asnaf}.dart
- [ ] Apply 2: lib/src/calculator.dart — maal, emas, perak, profesi,
      perdagangan, unggasIkan
- [ ] Apply 3: lib/src/calculator.dart — pertanian, ternak (kambing/sapi/unta),
      fitrah, fidyah
- [ ] Apply 4: example/main.dart — CLI demo semua jenis zakat
- [ ] Apply 5: test/ — 6 file test (nisab/config, maal, profesi+perdagangan,
      pertanian, ternak, fitrah+fidyah), target ≥ 60 test
- [ ] Verify: `dart test` hijau, `dart analyze` bersih,
      `dart pub publish --dry-run` lolos, `dart run example/main.dart` jalan
- [ ] Archive + README.md lengkap + git init/commit + buat repo GitHub
      `junanda24/daily-zakat` + push + verifikasi via API
- [ ] BUILT.md + profile README GitHub + catatan ~/memory/2026-12-09.md
