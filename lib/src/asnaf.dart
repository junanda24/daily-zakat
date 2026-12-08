/// Satu golongan penerima zakat (QS At-Taubah: 60).
class Asnaf {
  /// Nama golongan, mis. 'Fakir'.
  final String nama;

  /// Penjelasan singkat siapa yang termasuk golongan ini.
  final String penjelasan;

  const Asnaf(this.nama, this.penjelasan);
}

/// Delapan golongan (asnaf) yang berhak menerima zakat.
const List<Asnaf> delapanAsnaf = [
  Asnaf(
    'Fakir',
    'Orang yang tidak punya harta dan penghasilan sama sekali, atau '
        'penghasilannya kurang dari separuh kebutuhan pokoknya.',
  ),
  Asnaf(
    'Miskin',
    'Orang yang punya penghasilan tetapi tidak mencukupi kebutuhan pokok '
        'keluarganya.',
  ),
  Asnaf(
    'Amil',
    'Orang yang diangkat resmi untuk mengumpulkan, mengelola, dan '
        'menyalurkan zakat (mis. BAZNAS / LAZ).',
  ),
  Asnaf(
    'Muallaf',
    'Orang yang baru masuk Islam dan hatinya perlu dikuatkan.',
  ),
  Asnaf(
    'Riqab',
    'Budak / orang yang sedang memperjuangkan kebebasannya '
        '(dalam konteks modern: korban perdagangan manusia dan sejenisnya).',
  ),
  Asnaf(
    'Gharimin',
    'Orang yang berutang untuk kebutuhan pokok atau kebaikan, dan tidak '
        'mampu melunasinya.',
  ),
  Asnaf(
    'Fisabilillah',
    'Orang yang berjuang di jalan Allah — dakwah, pendidikan Islam, dan '
        'kegiatan sejenis yang tidak digaji.',
  ),
  Asnaf(
    'Ibnu Sabil',
    'Musafir yang kehabisan bekal di perjalanan, meski di kampungnya '
        'ia berkecukupan.',
  ),
];
