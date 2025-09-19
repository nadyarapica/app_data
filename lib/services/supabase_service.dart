import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/identitas.dart';

class SupabaseService {
  final client = Supabase.instance.client;

  // CREATE
  Future<void> insertIdentitas(Identitas i) async {
    try {
      await client.from('siswa').insert({
        'nisn': i.nisn,
        'nama_lengkap': i.namaLengkap,
        'jenis_kelamin': i.jenisKelamin,
        'agama': i.agama,
        'tempat_lahir': i.tempatLahir,
        'tanggal_lahir': _formatDate(i.tanggalLahir),
        'no_hp': i.noHp,
        'nik': i.nik,
        'jalan': i.jalan,
        'rt_rw': i.rtRw,
        'dusun': i.dusun,
        'desa': i.desa,
        'kecamatan': i.kecamatan,
        'kabupaten': i.kabupaten,
        'kode_pos': i.kodePos,
        'nama_ayah': i.namaAyah,
        'nama_ibu': i.namaIbu,
        'nama_wali': i.namaWali,
        'alamat_orang_tua': i.alamatOrangTua,
      });

      final siswa = await client
          .from('siswa')
          .select('id')
          .eq('nisn', i.nisn)
          .single();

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
    } catch (e) {
      throw Exception("Gagal menyimpan data: $e");
    }
  }

  // READ
  Future<List<Identitas>> getAllIdentitas() async {
    try {
      final response = await client.from('siswa').select('*');
      return (response as List)
          .map(
            (e) => Identitas(
              id: e['id']?.toString(),
              nisn: e['nisn'] ?? '',
              namaLengkap: e['nama_lengkap'] ?? '',
              jenisKelamin: e['jenis_kelamin'] ?? '',
              agama: e['agama'] ?? '',
              tempatLahir: e['tempat_lahir'] ?? '',
              tanggalLahir: e['tanggal_lahir']?.toString() ?? '',
              noHp: e['no_hp'] ?? '',
              nik: e['nik'] ?? '',
              jalan: e['jalan'] ?? '',
              rtRw: e['rt_rw'] ?? '',
              dusun: e['dusun'] ?? '',
              desa: e['desa'] ?? '',
              kecamatan: e['kecamatan'] ?? '',
              kabupaten: e['kabupaten'] ?? '',
              kodePos: e['kode_pos'] ?? '',
              namaAyah: e['nama_ayah'] ?? '',
              namaIbu: e['nama_ibu'] ?? '',
              namaWali: e['nama_wali'],
              alamatOrangTua: e['alamat_orang_tua'] ?? '',
            ),
          )
          .toList();
    } catch (e) {
      throw Exception("Gagal mengambil data: $e");
    }
  }

  // UPDATE
  Future<void> updateIdentitas(String id, Identitas i) async {
    try {
      await client
          .from('siswa')
          .update({
            'nisn': i.nisn,
            'nama_lengkap': i.namaLengkap,
            'jenis_kelamin': i.jenisKelamin,
            'agama': i.agama,
            'tempat_lahir': i.tempatLahir,
            'tanggal_lahir': _formatDate(i.tanggalLahir),
            'no_hp': i.noHp,
            'nik': i.nik,
            'jalan': i.jalan,
            'rt_rw': i.rtRw,
            'dusun': i.dusun,
            'desa': i.desa,
            'kecamatan': i.kecamatan,
            'kabupaten': i.kabupaten,
            'kode_pos': i.kodePos,
            'nama_ayah': i.namaAyah,
            'nama_ibu': i.namaIbu,
            'nama_wali': i.namaWali,
            'alamat_orang_tua': i.alamatOrangTua,
          })
          .eq('id', id);

      await client
          .from('orang_tua')
          .update({
            'nama_ayah': i.namaAyah.isNotEmpty ? i.namaAyah : "Tidak diketahui",
            'nama_ibu': i.namaIbu.isNotEmpty ? i.namaIbu : "Tidak diketahui",
            'alamat': i.alamatOrangTua.isNotEmpty ? i.alamatOrangTua : "",
          })
          .eq('siswa_id', id);

      if (i.namaWali != null && i.namaWali!.isNotEmpty) {
        final existingWali = await client
            .from('wali')
            .select('id')
            .eq('siswa_id', id)
            .maybeSingle();

        if (existingWali != null) {
          await client
              .from('wali')
              .update({'nama_wali': i.namaWali})
              .eq('siswa_id', id);
        } else {
          await client.from('wali').insert({
            'siswa_id': id,
            'nama_wali': i.namaWali,
          });
        }
      } else {
        await client.from('wali').delete().eq('siswa_id', id);
      }
    } catch (e) {
      throw Exception("Gagal memperbarui data: $e");
    }
  }

  // DELETE
  Future<void> deleteSiswa(String id) async {
    try {
      // Delete children first to avoid foreign key constraint errors
      await client.from('wali').delete().eq('siswa_id', id);
      await client.from('orang_tua').delete().eq('siswa_id', id);
      await client.from('siswa').delete().eq('id', id);
    } catch (e) {
      throw Exception("Gagal menghapus data: $e");
    }
  }

  String _formatDate(String input) {
    try {
      final parsed = DateTime.parse(input);
      return "${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}";
    } catch (e) {
      return input;
    }
  }
}
