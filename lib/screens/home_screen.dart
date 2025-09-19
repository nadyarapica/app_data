import 'package:flutter/material.dart';
import '../models/identitas.dart';
import '../services/supabase_service.dart';
import '../widgets/identitas_card.dart';
import 'detail_screen.dart';
import '../widgets/success_dialog.dart';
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
      print('Loading data...');
      final data = await supabaseService.getAllIdentitas();
      setState(() {
        daftarIdentitas = data;
        loading = false;
      });
      print('Loaded ${data.length} records');
    } catch (e) {
      setState(() => loading = false);
      print('Error loading data: $e');
      if (mounted) {
        SuccessDialog.showError(context, "Gagal load data: $e");
      }
    }
  }

  Future<void> _deleteWithConfirmation(Identitas identitas) async {
    if (identitas.id == null || identitas.id!.isEmpty) {
      print('Error: Invalid ID for delete - ${identitas.id}');
      SuccessDialog.showError(context, "Error: ID tidak valid untuk dihapus");
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Yakin ingin menghapus data ${identitas.namaLengkap}?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      LoadingDialog.show(context, message: 'Menghapus data...');

      try {
        print('Attempting to delete ID: ${identitas.id}');
        await supabaseService.deleteSiswa(identitas.id!);

        if (mounted) {
          LoadingDialog.hide(context);
          SuccessDialog.showDeleteSuccess(
            context,
            onConfirm: () {
              _loadData();
            },
          );
        }
      } catch (e) {
        print('Delete error: $e');
        if (mounted) {
          LoadingDialog.hide(context);
          SuccessDialog.showError(context, "Gagal menghapus data: $e");
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          "Daftar Identitas",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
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
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    "Belum ada data",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: daftarIdentitas.length,
              itemBuilder: (context, index) {
                final identitas = daftarIdentitas[index];
                return IdentitasCard(
                  identitas: identitas,
                  onTap: () async {
                    final refresh = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            DetailScreen(identitas: identitas),
                      ),
                    );
                    if (refresh == true) {
                      _loadData();
                    }
                  },
                  onEdit: () async {
                    print('Navigating to EditScreen for ID: ${identitas.id}');
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditScreen(identitas: identitas),
                      ),
                    );

                    if (result == true) {
                      _loadData();
                    }
                  },
                  onDelete: () => _deleteWithConfirmation(identitas),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const IdentitasFormPage()),
          );

          if (result == true) {
            _loadData();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Data'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
    );
  }
}
