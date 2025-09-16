import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Import Supabase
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

  // Controllers untuk semua input field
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

  // List untuk menyimpan hasil query dusun dari tabel Supabase
  List<String> _dusunSuggestions = [];

  @override
  void initState() {
    super.initState();
    final data = widget.identitas;

    // Isi controller dari data yang dikirim lewat parameter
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
    _alamatOrtuController =
        TextEditingController(text: data.alamatOrangTua);

    _fetchDusunSuggestions(); // Ambil daftar dusun dari Supabase
  }

  /// Ambil semua dusun unik dari tabel `wilayah` di Supabase
  Future<void> _fetchDusunSuggestions() async {
    final supabase = Supabase.instance.client;

    final response = await supabase
        .from('wilayah')
        .select('dusun')
        .order('dusun', ascending: true);

    setState(() {
      _dusunSuggestions =
          (response as List).map((e) => e['dusun'] as String).toList();
    });
  }

  /// Jika dusun dipilih → otomatis ambil data desa, kecamatan, kabupaten, kode pos
  Future<void> _fetchWilayahByDusun(String dusun) async {
    try {
      final supabase = Supabase.instance.client;

      final data = await supabase
          .from('wilayah')
          .select('desa, kecamatan, kabupaten, kode_pos')
          .eq('dusun', dusun)
          .maybeSingle();

      if (data != null) {
        setState(() {
          _desaController.text = data['desa'] ?? '';
          _kecamatanController.text = data['kecamatan'] ?? '';
          _kabupatenController.text = data['kabupaten'] ?? '';
          _kodePosController.text = data['kode_pos'] ?? '';
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal ambil data wilayah: $e")),
      );
    }
  }

  /// Update data identitas di list IdentitasData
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
        kodePos: _kodePosController.text,
        namaAyah: _ayahController.text,
        namaIbu: _ibuController.text,
        namaWali: _waliController.text.isEmpty ? null : _waliController.text,
        alamatOrangTua: _alamatOrtuController.text,
      );
      Navigator.pop(context);
    }
  }

  /// Widget input field biasa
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
          decoration:
              InputDecoration(labelText: label, border: InputBorder.none),
        ),
      ),
    );
  }

  /// Widget khusus untuk input Dusun dengan Autocomplete
  Widget _buildDusunAutocomplete() {
    return Autocomplete<String>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return const Iterable<String>.empty();
        }
        return _dusunSuggestions.where((String option) {
          return option
              .toLowerCase()
              .contains(textEditingValue.text.toLowerCase());
        });
      },
      onSelected: (String selection) {
        _dusunController.text = selection;
        _fetchWilayahByDusun(selection); // ambil data otomatis
      },
      fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
        controller.text = _dusunController.text;
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          decoration: const InputDecoration(
            labelText: "Dusun",
            border: OutlineInputBorder(),
          ),
          onEditingComplete: onEditingComplete,
        );
      },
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
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                _buildInputField("Jalan", _jalanController),
                _buildInputField("RT/RW", _rtRwController),
                _buildDusunAutocomplete(), // 🔹 pakai autocomplete
                _buildInputField("Desa", _desaController),
                _buildInputField("Kecamatan", _kecamatanController),
                _buildInputField("Kabupaten", _kabupatenController),
                _buildInputField("Kode Pos", _kodePosController),

                const SizedBox(height: 12),
                const Text("Orang Tua/Wali",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
