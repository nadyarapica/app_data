import 'package:app_data/services/supabase_service.dart';
import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/identitas.dart';
import '../widgets/identitas_card.dart';
import 'create_screen.dart';
import 'edit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SupabaseService supabaseService = SupabaseService();
  List<Identitas> daftarIdentitas = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await supabaseService.getAllIdentitas();
      setState(() {
        daftarIdentitas = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal load data: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Identitas"),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Colors.purple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : daftarIdentitas.isEmpty
              ? const Center(child: Text("Belum ada data"))
              : ListView.builder(
                  itemCount: daftarIdentitas.length,
                  itemBuilder: (context, index) {
                    final identitas = daftarIdentitas[index];
return IdentitasCard(
  identitas: identitas,
  onEdit: () async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditScreen(
          identitas: identitas,
        ),
      ),
    );
    _loadData(); // refresh setelah edit
  },
  onDelete: () async {
    await supabaseService.deleteSiswa(identitas.id!);
    _loadData(); // refresh setelah delete
  },
);

                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const IdentitasFormPage()),
          );
          _loadData(); // refresh setelah create
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
