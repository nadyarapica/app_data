import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/identitas.dart';

class SupabaseService {
  final client = Supabase.instance.client;

  // CREATE
 Future<void> insertIdentitas(Identitas i) async {
  // Pastikan semua kolom NOT NULL diisi
  await client.from('siswa').insert({
    'nisn': i.nisn,
    'nama_lengkap': i.namaLengkap,
    'jenis_kelamin': i.jenisKelamin,
    'agama': i.agama,
    'tempat_lahir': i.tempatLahir,
    'tanggal_lahir': i.tanggalLahir,
    'no_hp': i.noHp,
    'nik': i.nik,
    'jalan': i.jalan,
    'rt_rw': i.rtRw,
    'dusun': i.dusun,
    'desa': i.desa,
    'kecamatan': i.kecamatan,
    'kabupaten': i.kabupaten,
    'kode_pos': i.kodePos,
    'nama_ayah': i.namaAyah,       // <-- wajib
    'nama_ibu': i.namaIbu,         // <-- wajib
    'nama_wali': i.namaWali,       // opsional
    'alamat_orang_tua': i.alamatOrangTua, // opsional
  });



    final siswa = await client.from('siswa').select('id').eq('nisn', i.nisn).single();

  await client.from('orang_tua').insert({
  'siswa_id': siswa['id'],
  'nama_ayah': i.namaAyah.isNotEmpty ? i.namaAyah : "Tidak diketahui",
  'nama_ibu': i.namaIbu.isNotEmpty ? i.namaIbu : "Tidak diketahui",
  'alamat': i.alamatOrangTua.isNotEmpty ? i.alamatOrangTua : "",
});


    if (i.namaWali != null && i.namaWali!.isNotEmpty) {
      await client.from('wali').insert({
        'siswa_id': siswa['id'],
        'nama_wali': i.namaWali,
      });
    }
  }

  // READ
  Future<List<Map<String, dynamic>>> getSiswa() async {
    return await client.from('siswa').select('*');
  }

  // UPDATE
  Future<void> updateIdentitas(int id, Identitas i) async {
    await client.from('siswa').update({
      'nama_lengkap': i.namaLengkap,
      'jenis_kelamin': i.jenisKelamin,
      'agama': i.agama,
      'tempat_lahir': i.tempatLahir,
      'tanggal_lahir': i.tanggalLahir,
      'no_hp': i.noHp,
      'nik': i.nik,
      'jalan': i.jalan,
      'rt_rw': i.rtRw,
      'dusun': i.dusun,
      'desa': i.desa,
      'kecamatan': i.kecamatan,
      'kabupaten': i.kabupaten,
      'kode_pos': i.kodePos,
    }).eq('id', id);
  }

  // DELETE
  Future<void> deleteSiswa(int id) async {
    await client.from('siswa').delete().eq('id', id);
  }
  Future<List<Identitas>> getAllIdentitas() async {
  final response = await client.from('siswa').select('*');
  return (response as List)
      .map((e) => Identitas(
            nisn: e['nisn'],
            namaLengkap: e['nama_lengkap'],
            jenisKelamin: e['jenis_kelamin'],
            agama: e['agama'],
            tempatLahir: e['tempat_lahir'],
            tanggalLahir: e['tanggal_lahir'],
            noHp: e['no_hp'],
            nik: e['nik'],
            jalan: e['jalan'],
            rtRw: e['rt_rw'],
            dusun: e['dusun'],
            desa: e['desa'],
            kecamatan: e['kecamatan'],
            kabupaten: e['kabupaten'],
            kodePos: e['kode_pos'],
            namaAyah: e['nama_ayah'],
            namaIbu: e['nama_ibu'],
            namaWali: e['nama_wali'] ?? "",
            alamatOrangTua: e['alamat_orang_tua'] ?? "",
          ))
      .toList();
}

}
