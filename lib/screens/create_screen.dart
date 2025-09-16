import 'package:app_data/services/supabase_service.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/identitas.dart';
import '../data/identitas_data.dart';

class IdentitasFormPage extends StatefulWidget {
  final Identitas? identitas;

  const IdentitasFormPage({super.key, this.identitas});

  @override
  State<IdentitasFormPage> createState() => _IdentitasFormPageState();
}

class _IdentitasFormPageState extends State<IdentitasFormPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TabController _tabController;

  final SupabaseService supabaseService = SupabaseService();

  // 🔹 Untuk Autocomplete Dusun
  List<String> _dusunSuggestions = []; // daftar dusun dari database
  final TextEditingController _dusunController = TextEditingController();
  String? _selectedDusun;

  // Controllers untuk field lain
  final _nisnController = TextEditingController();
  final _namaController = TextEditingController();
  final _jkController = TextEditingController();
  final _agamaController = TextEditingController();
  final _tempatController = TextEditingController();
  final _tanggalController = TextEditingController();
  final _hpController = TextEditingController();
  final _nikController = TextEditingController();
  final _jalanController = TextEditingController();
  final _rtRwController = TextEditingController();
  final _desaController = TextEditingController();
  final _kecamatanController = TextEditingController();
  final _kabupatenController = TextEditingController();
  final _kodePosController = TextEditingController();
  final _ayahController = TextEditingController();
  final _ibuController = TextEditingController();
  final _waliController = TextEditingController();
  final _alamatOrtuController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // isi form jika ada data identitas sebelumnya
    if (widget.identitas != null) {
      final i = widget.identitas!;
      _nisnController.text = i.nisn;
      _namaController.text = i.namaLengkap;
      _jkController.text = i.jenisKelamin;
      _agamaController.text = i.agama;
      _tempatController.text = i.tempatLahir;
      _tanggalController.text = i.tanggalLahir;
      _hpController.text = i.noHp;
      _nikController.text = i.nik;
      _jalanController.text = i.jalan;
      _rtRwController.text = i.rtRw;
      _dusunController.text = i.dusun;
      _desaController.text = i.desa;
      _kecamatanController.text = i.kecamatan;
      _kabupatenController.text = i.kabupaten;
      _kodePosController.text = i.kodePos;
      _ayahController.text = i.namaAyah;
      _ibuController.text = i.namaIbu;
      _waliController.text = i.namaWali ?? "";
      _alamatOrtuController.text = i.alamatOrangTua;
    }

    // 🔹 Ambil daftar dusun dari tabel wilayah
    _fetchDusunSuggestions();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // 🔹 Ambil semua dusun dari tabel "wilayah"
  Future<void> _fetchDusunSuggestions() async {
    try {
      final supabase = Supabase.instance.client;
      final data = await supabase.from('wilayah').select('dusun');

      setState(() {
        _dusunSuggestions =
            (data as List).map((row) => row['dusun'] as String).toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal ambil daftar dusun: $e")),
      );
    }
  }

  // 🔹 Ambil data wilayah berdasarkan dusun yang dipilih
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

  void _saveIdentitas() {
    if (_formKey.currentState!.validate()) {
      final identitas = Identitas(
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

      if (widget.identitas == null) {
        IdentitasData.daftar.add(identitas);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Identitas berhasil ditambahkan')),
        );
      } else {
        final index = IdentitasData.daftar
            .indexWhere((e) => e.nisn == widget.identitas!.nisn);
        if (index != -1) IdentitasData.daftar[index] = identitas;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data berhasil diperbarui')),
        );
      }

      Navigator.pop(context);
    }
  }

  Widget _buildInput(IconData icon, String label, TextEditingController c,
      {bool required = true, TextInputType? type}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(icon, color: Colors.blueAccent),
        title: TextFormField(
          controller: c,
          keyboardType: type,
          validator: required
              ? (val) => (val == null || val.isEmpty) ? "Wajib diisi" : null
              : null,
          decoration: InputDecoration(
            labelText: label,
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.identitas == null
            ? "Tambah Identitas"
            : "Edit Identitas"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.person), text: "Pribadi"),
            Tab(icon: Icon(Icons.home), text: "Alamat"),
            Tab(icon: Icon(Icons.family_restroom), text: "Ortu"),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: TabBarView(
          controller: _tabController,
          children: [
            // 🔹 Tab Data Pribadi
            ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _buildInput(Icons.badge, "NISN", _nisnController,
                    type: TextInputType.number),
                _buildInput(Icons.person, "Nama Lengkap", _namaController),

                // Dropdown Jenis Kelamin
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.wc),
                    labelText: "Jenis Kelamin",
                    border: OutlineInputBorder(),
                  ),
                  value: _jkController.text.isNotEmpty
                      ? _jkController.text
                      : null,
                  items: ["Laki-laki", "Perempuan"]
                      .map((jk) =>
                          DropdownMenuItem(value: jk, child: Text(jk)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) _jkController.text = value;
                  },
                ),
                const SizedBox(height: 12),

                // Dropdown Agama
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.account_balance),
                    labelText: "Agama",
                    border: OutlineInputBorder(),
                  ),
                  value: _agamaController.text.isNotEmpty
                      ? _agamaController.text
                      : null,
                  items: [
                    "Islam",
                    "Kristen",
                    "Katolik",
                    "Hindu",
                    "Buddha",
                    "Konghucu"
                  ]
                      .map((agama) => DropdownMenuItem(
                          value: agama, child: Text(agama)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) _agamaController.text = value;
                  },
                ),
                const SizedBox(height: 12),

                _buildInput(Icons.location_city, "Tempat Lahir",
                    _tempatController),
                _buildInput(Icons.calendar_today, "Tanggal Lahir",
                    _tanggalController),
                _buildInput(Icons.phone, "No. HP", _hpController,
                    type: TextInputType.phone),
                _buildInput(Icons.credit_card, "NIK", _nikController),
              ],
            ),

            // 🔹 Tab Alamat
            ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _buildInput(Icons.map, "Jalan", _jalanController),
                _buildInput(
                    Icons.format_list_numbered, "RT/RW", _rtRwController),

                // 🔹 Autocomplete untuk Dusun
                Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: const Icon(Icons.home_work, color: Colors.blue),
                    title: Autocomplete<String>(
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text.isEmpty) {
                          return const Iterable<String>.empty();
                        }
                        return _dusunSuggestions.where((dusun) =>
                            dusun.toLowerCase().contains(
                                textEditingValue.text.toLowerCase()));
                      },
                      onSelected: (String selection) {
                        _selectedDusun = selection;
                        _dusunController.text = selection;
                        _fetchWilayahByDusun(selection); // 🔹 isi otomatis
                      },
                      fieldViewBuilder: (context, controller, focusNode,
                          onEditingComplete) {
                        controller.text = _dusunController.text;
                        return TextFormField(
                          controller: controller,
                          focusNode: focusNode,
                          decoration: const InputDecoration(
                            labelText: "Dusun",
                            border: InputBorder.none,
                          ),
                          onEditingComplete: onEditingComplete,
                        );
                      },
                    ),
                  ),
                ),

                // Field otomatis terisi
                _buildInput(Icons.location_on, "Desa", _desaController),
                _buildInput(
                    Icons.apartment, "Kecamatan", _kecamatanController),
                _buildInput(
                    Icons.location_city, "Kabupaten", _kabupatenController),
                _buildInput(Icons.local_post_office, "Kode Pos",
                    _kodePosController,
                    type: TextInputType.number),
              ],
            ),

            // 🔹 Tab Orang Tua / Wali
            ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _buildInput(Icons.male, "Nama Ayah", _ayahController),
                _buildInput(Icons.female, "Nama Ibu", _ibuController),
                _buildInput(Icons.group, "Nama Wali (opsional)",
                    _waliController,
                    required: false),
                _buildInput(Icons.home, "Alamat Orang Tua",
                    _alamatOrtuController),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveIdentitas,
        icon: const Icon(Icons.save),
        label: const Text("Simpan"),
      ),
    );
  }
}
