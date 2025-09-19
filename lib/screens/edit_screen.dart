import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/services.dart'; // Untuk inputFormatters
import '../models/identitas.dart';
import '../services/supabase_service.dart';
import '../widgets/success_dialog.dart';

class EditScreen extends StatefulWidget {
  final Identitas identitas;

  const EditScreen({super.key, required this.identitas});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final supabaseService = SupabaseService();
  late TabController _tabController;

  // Untuk Autocomplete Dusun
  List<String> _dusunSuggestions = [];
  late TextEditingController _dusunController;
  String? _selectedDusun;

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
    _tabController = TabController(length: 3, vsync: this);
    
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

    _fetchDusunSuggestions();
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

  Future<void> _updateStudent() async {
    if (_formKey.currentState!.validate()) {
      if (widget.identitas.id == null || widget.identitas.id!.isEmpty) {
        SuccessDialog.showError(context, "Error: ID tidak valid. Data tidak dapat diperbarui.");
        return;
      }

      LoadingDialog.show(context, message: 'Memperbarui data...');

      try {
        final updated = Identitas(
          id: widget.identitas.id,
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

        await supabaseService.updateIdentitas(widget.identitas.id!, updated);
        
        if (mounted) {
          LoadingDialog.hide(context);
          SuccessDialog.showUpdateSuccess(
            context,
            onConfirm: () {
              Navigator.pop(context, true);
            },
          );
        }
      } catch (e) {
        if (mounted) {
          LoadingDialog.hide(context);
          SuccessDialog.showError(context, "Gagal update: $e");
        }
      }
    }
  }

  Widget _buildInputField(String label, TextEditingController controller, IconData icon,
      {bool required = true, TextInputType? type, bool digitsOnly = false}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: TextFormField(
          controller: controller,
          keyboardType: type,
          inputFormatters: digitsOnly
              ? [FilteringTextInputFormatter.digitsOnly] // Batasi hanya angka
              : label == "RT/RW"
                  ? [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d/]')), // Izinkan angka dan tanda "/"
                    ]
                  : null,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, color: Colors.blueAccent),
            border: InputBorder.none,
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
          validator: required 
              ? (val) => val == null || val.trim().isEmpty ? "Wajib diisi" : null
              : null,
        ),
      ),
    );
  }

  Widget _buildDropdownField(String label, TextEditingController controller, List<String> items, IconData icon) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: DropdownButtonFormField<String>(
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, color: Colors.blueAccent),
            border: InputBorder.none,
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
          value: controller.text.isNotEmpty ? controller.text : null,
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
          validator: (val) => val == null ? "Wajib dipilih" : null,
          onChanged: (value) {
            if (value != null) controller.text = value;
          },
        ),
      ),
    );
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: TextFormField(
          controller: controller,
          readOnly: true,
          onTap: () async {
            DateTime? pickedDate = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
            );
            if (pickedDate != null) {
              controller.text = pickedDate.toIso8601String().split('T')[0];
            }
          },
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: const Icon(Icons.calendar_today, color: Colors.blueAccent),
            border: InputBorder.none,
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
          validator: (val) => (val == null || val.isEmpty) ? "Wajib diisi" : null,
        ),
      ),
    );
  }

  Widget _buildDusunField() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Autocomplete<String>(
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
          fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
            controller.text = _dusunController.text;
            return TextFormField(
              controller: controller,
              focusNode: focusNode,
              decoration: const InputDecoration(
                labelText: "Dusun",
                prefixIcon: Icon(Icons.home_work, color: Colors.blueAccent),
                border: InputBorder.none,
                filled: true,
                fillColor: Colors.grey,
              ),
              validator: (val) => (val == null || val.isEmpty) ? "Wajib diisi" : null,
              onEditingComplete: onEditingComplete,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Edit Identitas",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Colors.purple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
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
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    border: Border.all(color: Colors.blue.shade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info, color: Colors.blue, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "ID: ${widget.identitas.id ?? 'NULL'}",
                        style: const TextStyle(fontSize: 12, color: Colors.blue),
                      ),
                    ],
                  ),
                ),
                _buildInputField("NISN", _nisnController, Icons.badge,
                    type: TextInputType.number, digitsOnly: true),
                _buildInputField("Nama Lengkap", _namaController, Icons.person),
                _buildDropdownField("Jenis Kelamin", _jkController, 
                    ["Laki-laki", "Perempuan"], Icons.wc),
                _buildDropdownField("Agama", _agamaController, 
                    ["Islam", "Kristen", "Katolik", "Hindu", "Buddha", "Konghucu"], 
                    Icons.account_balance),
                _buildInputField("Tempat Lahir", _tempatController, Icons.location_city),
                _buildDateField("Tanggal Lahir", _tanggalController),
                _buildInputField("No HP", _hpController, Icons.phone,
                    type: TextInputType.phone, digitsOnly: true),
                _buildInputField("NIK", _nikController, Icons.credit_card,
                    type: TextInputType.number, digitsOnly: true),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildInputField("Jalan", _jalanController, Icons.map),
                _buildInputField("RT/RW", _rtRwController, Icons.format_list_numbered, digitsOnly: true),
                _buildDusunField(),
                _buildInputField("Desa", _desaController, Icons.location_on),
                _buildInputField("Kecamatan", _kecamatanController, Icons.apartment),
                _buildInputField("Kabupaten", _kabupatenController, Icons.location_city),
                _buildInputField("Kode Pos", _kodePosController, Icons.local_post_office,
                    type: TextInputType.number, digitsOnly: true),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildInputField("Nama Ayah", _ayahController, Icons.male),
                _buildInputField("Nama Ibu", _ibuController, Icons.female),
                _buildInputField("Nama Wali", _waliController, Icons.group, required: false),
                _buildInputField("Alamat Orang Tua", _alamatOrtuController, Icons.home, required: false),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _updateStudent,
        icon: const Icon(Icons.save),
        label: const Text("Update"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
    );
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
}