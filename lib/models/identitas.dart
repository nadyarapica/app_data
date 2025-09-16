class Identitas {
  String nisn;
  String namaLengkap;
  String jenisKelamin;
  String agama;
  String tempatLahir;
  String tanggalLahir;
  String noHp;
  String nik;
  String jalan;
  String rtRw;
  String dusun;
  String desa;
  String kecamatan;
  String kabupaten;
  String provinsi;
  String kodePos;
  String namaAyah;
  String namaIbu;
  String? namaWali;
  String alamatOrangTua;

  Identitas({
    required this.nisn,
    required this.namaLengkap,
    required this.jenisKelamin,
    required this.agama,
    required this.tempatLahir,
    required this.tanggalLahir,
    required this.noHp,
    required this.nik,
    required this.jalan,
    required this.rtRw,
    required this.dusun,
    required this.desa,
    required this.kecamatan,
    required this.kabupaten,
    required this.provinsi,
    required this.kodePos,
    required this.namaAyah,
    required this.namaIbu,
    this.namaWali,
    required this.alamatOrangTua,
  });
}
