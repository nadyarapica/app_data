import 'package:flutter/material.dart';
import '../models/identitas.dart';
import '../data/identitas_data.dart';

class EditScreen extends StatefulWidget {
  final Identitas identitas;
  final int index;

  const EditScreen({super.key, required this.identitas, required this.index});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();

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
  late TextEditingController _provinsiController;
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
    _provinsiController = TextEditingController(text: data.provinsi);
    _kodePosController = TextEditingController(text: data.kodePos);
    _ayahController = TextEditingController(text: data.namaAyah);
    _ibuController = TextEditingController(text: data.namaIbu);
    _waliController = TextEditingController(text: data.namaWali ?? "");
    _alamatOrtuController =
        TextEditingController(text: data.alamatOrangTua);
  }

  void _updateStudent() {
    if (_formKey.currentState!.validate()) {
      IdentitasData.daftar[widget.index] = Identitas(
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
        provinsi: _provinsiController.text,
        kodePos: _kodePosController.text,
        namaAyah: _ayahController.text,
        namaIbu: _ibuController.text,
        namaWali: _waliController.text.isEmpty ? null : _waliController.text,
        alamatOrangTua: _alamatOrtuController.text,
      );
      Navigator.pop(context);
    }
  }

  Widget _buildInputField(String label, TextEditingController controller,
      {String? Function(String?)? validator}) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.lightBlueAccent, width: 1),
      ),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: TextFormField(
          controller: controller,
          validator: validator ?? (val) => val!.isEmpty ? "Wajib diisi" : null,
          decoration: InputDecoration(labelText: label, border: InputBorder.none),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Identitas")),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFB3E5FC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Text("Data Pribadi",
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                _buildInputField("NISN", _nisnController),
                _buildInputField("Nama Lengkap", _namaController),
                _buildInputField("Jenis Kelamin", _jkController),
                _buildInputField("Agama", _agamaController),
                _buildInputField("Tempat Lahir", _tempatController),
                _buildInputField("Tanggal Lahir", _tanggalController),
                _buildInputField("No. HP", _hpController),
                _buildInputField("NIK", _nikController),

                const SizedBox(height: 12),
                const Text("Alamat",
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                _buildInputField("Jalan", _jalanController),
                _buildInputField("RT/RW", _rtRwController),
                _buildInputField("Dusun", _dusunController),
                _buildInputField("Desa", _desaController),
                _buildInputField("Kecamatan", _kecamatanController),
                _buildInputField("Kabupaten", _kabupatenController),
                _buildInputField("Provinsi", _provinsiController),
                _buildInputField("Kode Pos", _kodePosController),

                const SizedBox(height: 12),
                const Text("Orang Tua/Wali",
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                _buildInputField("Nama Ayah", _ayahController),
                _buildInputField("Nama Ibu", _ibuController),
                _buildInputField("Nama Wali (opsional)", _waliController,
                    validator: (_) => null),
                _buildInputField("Alamat Orang Tua", _alamatOrtuController),

                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _updateStudent,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightBlueAccent,
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 24),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Update",
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
