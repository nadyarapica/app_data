class Identitas {
  final String? id;
  final String nisn;
  final String namaLengkap;
  final String jenisKelamin;
  final String agama;
  final String tempatLahir;
  final String tanggalLahir;
  final String noHp;
  final String nik;
  final String jalan;
  final String rtRw;
  final String dusun;
  final String desa;
  final String kecamatan;
  final String kabupaten;
  final String kodePos;
  final String namaAyah;
  final String namaIbu;
  final String? namaWali;
  final String alamatOrangTua;

  Identitas({
    this.id,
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
    required this.kodePos,
    required this.namaAyah,
    required this.namaIbu,
    this.namaWali,
    required this.alamatOrangTua,
  });

  factory Identitas.fromJson(Map<String, dynamic> json) {
    return Identitas(
      id: json['id']?.toString(),
      nisn: json['nisn'] ?? '',
      namaLengkap: json['nama_lengkap'] ?? '',
      jenisKelamin: json['jenis_kelamin'] ?? '',
      agama: json['agama'] ?? '',
      tempatLahir: json['tempat_lahir'] ?? '',
      tanggalLahir: json['tanggal_lahir'] ?? '',
      noHp: json['no_hp'] ?? '',
      nik: json['nik'] ?? '',
      jalan: json['jalan'] ?? '',
      rtRw: json['rt_rw'] ?? '',
      dusun: json['dusun'] ?? '',
      desa: json['desa'] ?? '',
      kecamatan: json['kecamatan'] ?? '',
      kabupaten: json['kabupaten'] ?? '',
      kodePos: json['kode_pos'] ?? '',
      namaAyah: json['nama_ayah'] ?? '',
      namaIbu: json['nama_ibu'] ?? '',
      namaWali: json['nama_wali'],
      alamatOrangTua: json['alamat_orang_tua'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nisn': nisn,
      'nama_lengkap': namaLengkap,
      'jenis_kelamin': jenisKelamin,
      'agama': agama,
      'tempat_lahir': tempatLahir,
      'tanggal_lahir': tanggalLahir,
      'no_hp': noHp,
      'nik': nik,
      'jalan': jalan,
      'rt_rw': rtRw,
      'dusun': dusun,
      'desa': desa,
      'kecamatan': kecamatan,
      'kabupaten': kabupaten,
      'kode_pos': kodePos,
      'nama_ayah': namaAyah,
      'nama_ibu': namaIbu,
      'nama_wali': namaWali,
      'alamat_orang_tua': alamatOrangTua,
    };
  }
}