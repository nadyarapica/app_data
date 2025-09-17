import 'package:flutter/material.dart';
import '../models/identitas.dart';
import '../services/supabase_service.dart'; // pastikan path benar

class EditScreen extends StatefulWidget {
  final Identitas identitas;

  const EditScreen({super.key, required this.identitas});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  final supabaseService = SupabaseService();

  // Controllers
  late TextEditingController _nisnController;
  late TextEditingController _namaController;
  late TextEditingController _jkController;
  late TextEditingController _agamaController;
  late TextEditingController _tempatController;
  late TextEditingController _tanggalController;
  late TextEditingController _hpController;
  late TextEditingController _nikController;
  late TextEditingController _jalanController;
  late TextEditingController _rtRwController;
  late TextEditingController _dusunController;
  late TextEditingController _desaController;
  late TextEditingController _kecamatanController;
  late TextEditingController _kabupatenController;
  late TextEditingController _kodePosController;
  late TextEditingController _ayahController;
  late TextEditingController _ibuController;
  late TextEditingController _waliController;
  late TextEditingController _alamatOrtuController;

  @override
  void initState() {
    super.initState();
    final data = widget.identitas;

    _nisnController = TextEditingController(text: data.nisn);
    _namaController = TextEditingController(text: data.namaLengkap);
    _jkController = TextEditingController(text: data.jenisKelamin);
    _agamaController = TextEditingController(text: data.agama);
    _tempatController = TextEditingController(text: data.tempatLahir);
    _tanggalController = TextEditingController(text: data.tanggalLahir);
    _hpController = TextEditingController(text: data.noHp);
    _nikController = TextEditingController(text: data.nik);
    _jalanController = TextEditingController(text: data.jalan);
    _rtRwController = TextEditingController(text: data.rtRw);
    _dusunController = TextEditingController(text: data.dusun);
    _desaController = TextEditingController(text: data.desa);
    _kecamatanController = TextEditingController(text: data.kecamatan);
    _kabupatenController = TextEditingController(text: data.kabupaten);
    _kodePosController = TextEditingController(text: data.kodePos);
    _ayahController = TextEditingController(text: data.namaAyah);
    _ibuController = TextEditingController(text: data.namaIbu);
    _waliController = TextEditingController(text: data.namaWali ?? "");
    _alamatOrtuController = TextEditingController(text: data.alamatOrangTua);
  }

  Future<void> _updateStudent() async {
    if (_formKey.currentState!.validate()) {
      try {
        final updated = Identitas(
          id: widget.identitas.id, // ID lama tetap dipakai
          nisn: _nisnController.text,
          namaLengkap: _namaController.text,
          jenisKelamin: _jkController.text,
          agama: _agamaController.text,
          tempatLahir: _tempatController.text,
          tanggalLahir: _tanggalController.text,
          noHp: _hpController.text,
          nik: _nikController.text,
          jalan: _jalanController.text,
          rtRw: _rtRwController.text,
          dusun: _dusunController.text,
          desa: _desaController.text,
          kecamatan: _kecamatanController.text,
          kabupaten: _kabupatenController.text,
          kodePos: _kodePosController.text,
          namaAyah: _ayahController.text,
          namaIbu: _ibuController.text,
          namaWali: _waliController.text.isEmpty ? null : _waliController.text,
          alamatOrangTua: _alamatOrtuController.text,
        );

        if (widget.identitas.id != null) {
          await supabaseService.updateIdentitas(widget.identitas.id!, updated);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Data berhasil diperbarui")),
            );
            Navigator.pop(context, true); // biar Home refresh
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Gagal update: ID kosong")),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Gagal update: $e")),
          );
        }
      }
    }
  }

  Widget _buildInputField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label, border: OutlineInputBorder()),
        validator: (val) => val == null || val.isEmpty ? "Wajib diisi" : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Identitas")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildInputField("NISN", _nisnController),
              _buildInputField("Nama Lengkap", _namaController),
              _buildInputField("Jenis Kelamin", _jkController),
              _buildInputField("Agama", _agamaController),
              _buildInputField("Tempat Lahir", _tempatController),
              _buildInputField("Tanggal Lahir", _tanggalController),
              _buildInputField("No HP", _hpController),
              _buildInputField("NIK", _nikController),
              _buildInputField("Jalan", _jalanController),
              _buildInputField("RT/RW", _rtRwController),
              _buildInputField("Dusun", _dusunController),
              _buildInputField("Desa", _desaController),
              _buildInputField("Kecamatan", _kecamatanController),
              _buildInputField("Kabupaten", _kabupatenController),
              _buildInputField("Kode Pos", _kodePosController),
              _buildInputField("Nama Ayah", _ayahController),
              _buildInputField("Nama Ibu", _ibuController),
              _buildInputField("Nama Wali", _waliController),
              _buildInputField("Alamat Orang Tua", _alamatOrtuController),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _updateStudent,
                child: const Text("Update"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
