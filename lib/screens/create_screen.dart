import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/services.dart'; // Untuk inputFormatters
import '../models/identitas.dart';
import '../services/supabase_service.dart';
import '../widgets/success_dialog.dart';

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

  // Untuk Autocomplete Dusun
  List<String> _dusunSuggestions = [];
  final TextEditingController _dusunController = TextEditingController();
  String? _selectedDusun;

  // Controllers field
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

    _fetchDusunSuggestions();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nisnController.dispose();
    _namaController.dispose();
    _jkController.dispose();
    _agamaController.dispose();
    _tempatController.dispose();
    _tanggalController.dispose();
    _hpController.dispose();
    _nikController.dispose();
    _jalanController.dispose();
    _rtRwController.dispose();
    _dusunController.dispose();
    _desaController.dispose();
    _kecamatanController.dispose();
    _kabupatenController.dispose();
    _kodePosController.dispose();
    _ayahController.dispose();
    _ibuController.dispose();
    _waliController.dispose();
    _alamatOrtuController.dispose();
    super.dispose();
  }

  Future<void> _fetchDusunSuggestions() async {
    try {
      final supabase = Supabase.instance.client;
      final data = await supabase.from('wilayah').select('dusun');
      setState(() {
        _dusunSuggestions = (data as List).map((row) => row['dusun'] as String).toList();
      });
    } catch (e) {
      if (mounted) {
        SuccessDialog.showError(context, "Gagal ambil dusun: $e");
      }
    }
  }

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
      if (mounted) {
        SuccessDialog.showError(context, "Gagal ambil wilayah: $e");
      }
    }
  }

  Future<void> _saveIdentitas() async {
    if (_formKey.currentState!.validate()) {
      LoadingDialog.show(
        context, 
        message: widget.identitas == null ? 'Menyimpan data...' : 'Memperbarui data...'
      );

      try {
        final identitas = Identitas(
          id: widget.identitas?.id,
          nisn: _nisnController.text.trim(),
          namaLengkap: _namaController.text.trim(),
          jenisKelamin: _jkController.text.trim(),
          agama: _agamaController.text.trim(),
          tempatLahir: _tempatController.text.trim(),
          tanggalLahir: _tanggalController.text.trim(),
          noHp: _hpController.text.trim(),
          nik: _nikController.text.trim(),
          jalan: _jalanController.text.trim(),
          rtRw: _rtRwController.text.trim(),
          dusun: _dusunController.text.trim(),
          desa: _desaController.text.trim(),
          kecamatan: _kecamatanController.text.trim(),
          kabupaten: _kabupatenController.text.trim(),
          kodePos: _kodePosController.text.trim(),
          namaAyah: _ayahController.text.trim().isNotEmpty ? _ayahController.text.trim() : "Tidak diketahui",
          namaIbu: _ibuController.text.trim().isNotEmpty ? _ibuController.text.trim() : "Tidak diketahui",
          namaWali: _waliController.text.trim().isEmpty ? null : _waliController.text.trim(),
          alamatOrangTua: _alamatOrtuController.text.trim(),
        );

        if (widget.identitas == null) {
          await supabaseService.insertIdentitas(identitas);
          
          if (mounted) {
            LoadingDialog.hide(context);
            SuccessDialog.showSaveSuccess(
              context,
              onConfirm: () {
                Navigator.pop(context, true);
              },
            );
          }
        } else {
          if (widget.identitas!.id == null || widget.identitas!.id!.isEmpty) {
            throw Exception("ID tidak valid untuk update");
          }
          await supabaseService.updateIdentitas(widget.identitas!.id!, identitas);
          
          if (mounted) {
            LoadingDialog.hide(context);
            SuccessDialog.showUpdateSuccess(
              context,
              onConfirm: () {
                Navigator.pop(context, true);
              },
            );
          }
        }
      } catch (e) {
        if (mounted) {
          LoadingDialog.hide(context);
          SuccessDialog.showError(context, "Gagal simpan: $e");
        }
      }
    }
  }

  Widget _buildInput(IconData icon, String label, TextEditingController c,
      {bool required = true, TextInputType? type, bool digitsOnly = false}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(icon, color: Colors.blueAccent),
        title: TextFormField(
          controller: c,
          keyboardType: type,
          inputFormatters: digitsOnly
              ? [FilteringTextInputFormatter.digitsOnly] // Batasi hanya angka
              : label == "RT/RW"
                  ? [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d/]')), // Izinkan angka dan tanda "/"
                    ]
                  : null,
          validator: required
              ? (val) => (val == null || val.trim().isEmpty) ? "Wajib diisi" : null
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
        title: Text(
          widget.identitas == null ? "Tambah Identitas" : "Edit Identitas",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Colors.purple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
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
            ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _buildInput(Icons.badge, "NISN", _nisnController,
                    type: TextInputType.number, digitsOnly: true),
                _buildInput(Icons.person, "Nama Lengkap", _namaController),
                Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: const Icon(Icons.wc, color: Colors.blueAccent),
                    title: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: "Jenis Kelamin",
                        border: InputBorder.none,
                      ),
                      value: _jkController.text.isNotEmpty ? _jkController.text : null,
                      items: ["Laki-laki", "Perempuan"]
                          .map((jk) => DropdownMenuItem(value: jk, child: Text(jk)))
                          .toList(),
                      validator: (val) => val == null ? "Wajib dipilih" : null,
                      onChanged: (value) {
                        if (value != null) _jkController.text = value;
                      },
                    ),
                  ),
                ),
                Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: const Icon(Icons.account_balance, color: Colors.blueAccent),
                    title: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: "Agama",
                        border: InputBorder.none,
                      ),
                      value: _agamaController.text.isNotEmpty ? _agamaController.text : null,
                      items: [
                        "Islam",
                        "Kristen",
                        "Katolik",
                        "Hindu",
                        "Buddha",
                        "Konghucu"
                      ]
                          .map((agama) => DropdownMenuItem(value: agama, child: Text(agama)))
                          .toList(),
                      validator: (val) => val == null ? "Wajib dipilih" : null,
                      onChanged: (value) {
                        if (value != null) _agamaController.text = value;
                      },
                    ),
                  ),
                ),
                _buildInput(Icons.location_city, "Tempat Lahir", _tempatController),
                Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today, color: Colors.blueAccent),
                    title: TextFormField(
                      controller: _tanggalController,
                      readOnly: true,
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        );
                        if (pickedDate != null) {
                          _tanggalController.text =
                              pickedDate.toIso8601String().split('T')[0];
                        }
                      },
                      validator: (val) =>
                          (val == null || val.isEmpty) ? "Wajib diisi" : null,
                      decoration: const InputDecoration(
                        labelText: "Tanggal Lahir",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                _buildInput(Icons.phone, "No. HP", _hpController,
                    type: TextInputType.phone, digitsOnly: true),
                _buildInput(Icons.credit_card, "NIK", _nikController,
                    type: TextInputType.number, digitsOnly: true),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _buildInput(Icons.map, "Jalan", _jalanController),
                _buildInput(Icons.format_list_numbered, "RT/RW", _rtRwController, digitsOnly: true),
                Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: const Icon(Icons.home_work, color: Colors.blue),
                    title: Autocomplete<String>(
                      optionsBuilder: (TextEditingValue val) {
                        if (val.text.isEmpty) return const Iterable<String>.empty();
                        return _dusunSuggestions.where((d) =>
                            d.toLowerCase().contains(val.text.toLowerCase()));
                      },
                      onSelected: (String selection) {
                        _selectedDusun = selection;
                        _dusunController.text = selection;
                        _fetchWilayahByDusun(selection);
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
                          validator: (val) =>
                              (val == null || val.isEmpty) ? "Wajib diisi" : null,
                          onEditingComplete: onEditingComplete,
                        );
                      },
                    ),
                  ),
                ),
                _buildInput(Icons.location_on, "Desa", _desaController),
                _buildInput(Icons.apartment, "Kecamatan", _kecamatanController),
                _buildInput(Icons.location_city, "Kabupaten", _kabupatenController),
                _buildInput(Icons.local_post_office, "Kode Pos", _kodePosController,
                    type: TextInputType.number, digitsOnly: true),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _buildInput(Icons.male, "Nama Ayah", _ayahController, required: true),
                _buildInput(Icons.female, "Nama Ibu", _ibuController, required: true),
                _buildInput(Icons.group, "Nama Wali (opsional)", _waliController, required: false),
                _buildInput(Icons.home, "Alamat Orang Tua", _alamatOrtuController, required: false),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveIdentitas,
        icon: const Icon(Icons.save),
        label: const Text("Simpan"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
    );
  }
}