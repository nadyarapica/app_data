import 'package:flutter/material.dart';
import '../models/identitas.dart';
import '../services/supabase_service.dart';
import '../widgets/success_dialog.dart';
import 'edit_screen.dart';

class DetailScreen extends StatefulWidget {
  final Identitas identitas;

  const DetailScreen({super.key, required this.identitas});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final SupabaseService supabaseService = SupabaseService();

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.blueAccent, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent, size: 28),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blueAccent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blueAccent, Colors.transparent],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteWithConfirmation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red, size: 28),
            const SizedBox(width: 8),
            const Text('Konfirmasi Hapus'),
          ],
        ),
        content: Text(
          'Yakin ingin menghapus data ${widget.identitas.namaLengkap}?\n\nTindakan ini tidak dapat dibatalkan.',
          style: const TextStyle(height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      // Show loading
      LoadingDialog.show(context, message: 'Menghapus data...');
      
      try {
        await supabaseService.deleteSiswa(widget.identitas.id!);
        
        // Hide loading
        if (mounted) LoadingDialog.hide(context);
        
        // Show success dialog
        if (mounted) {
          SuccessDialog.showDeleteSuccess(
            context,
            onConfirm: () {
              Navigator.pop(context, true); // Return to home with refresh flag
            },
          );
        }
      } catch (e) {
        // Hide loading
        if (mounted) LoadingDialog.hide(context);
        
        // Show error dialog
        if (mounted) {
          SuccessDialog.showError(context, "Gagal menghapus data: $e");
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final identitas = widget.identitas;
    
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          identitas.namaLengkap,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
        actions: [
          IconButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditScreen(identitas: identitas),
                ),
              );
              
              // Jika edit berhasil, kembali ke home dengan flag refresh
              if (result == true && mounted) {
                Navigator.pop(context, true);
              }
            },
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Data',
          ),
          IconButton(
            onPressed: _deleteWithConfirmation,
            icon: const Icon(Icons.delete),
            tooltip: 'Hapus Data',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.blue, Colors.purple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 50, color: Colors.blue),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    identitas.namaLengkap,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'NISN: ${identitas.nisn}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            
            // Data Pribadi Section
            _buildSectionTitle('Data Pribadi', Icons.person),
            _buildDetailRow(Icons.wc, "Jenis Kelamin", identitas.jenisKelamin),
            _buildDetailRow(Icons.account_balance, "Agama", identitas.agama),
            _buildDetailRow(Icons.location_city, "Tempat Lahir", identitas.tempatLahir),
            _buildDetailRow(Icons.calendar_today, "Tanggal Lahir", identitas.tanggalLahir),
            _buildDetailRow(Icons.phone, "No. Telp", identitas.noHp),
            _buildDetailRow(Icons.credit_card, "NIK", identitas.nik),

            // Alamat Section
            _buildSectionTitle('Alamat', Icons.home),
            _buildDetailRow(Icons.map, "Alamat Lengkap", 
                "${identitas.jalan}, RT/RW ${identitas.rtRw}"),
            _buildDetailRow(Icons.home_work, "Dusun", identitas.dusun),
            _buildDetailRow(Icons.location_on, "Desa", identitas.desa),
            _buildDetailRow(Icons.apartment, "Kecamatan", identitas.kecamatan),
            _buildDetailRow(Icons.location_city, "Kabupaten", identitas.kabupaten),
            _buildDetailRow(Icons.local_post_office, "Kode Pos", identitas.kodePos),

            // Orang Tua Section
            _buildSectionTitle('Data Orang Tua', Icons.family_restroom),
            _buildDetailRow(Icons.male, "Nama Ayah", identitas.namaAyah),
            _buildDetailRow(Icons.female, "Nama Ibu", identitas.namaIbu),
            if (identitas.namaWali != null && identitas.namaWali!.isNotEmpty)
              _buildDetailRow(Icons.group, "Nama Wali", identitas.namaWali!),
            if (identitas.alamatOrangTua.isNotEmpty)
              _buildDetailRow(Icons.home, "Alamat Orang Tua", identitas.alamatOrangTua),

            const SizedBox(height: 100), // Space untuk floating buttons
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditScreen(identitas: identitas),
                ),
              );
              
              // Jika edit berhasil, kembali ke home dengan flag refresh
              if (result == true && mounted) {
                Navigator.pop(context, true);
              }
            },
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            heroTag: "edit",
            child: const Icon(Icons.edit),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            onPressed: _deleteWithConfirmation,
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            heroTag: "delete",
            child: const Icon(Icons.delete),
          ),
        ],
      ),
    );
  }
}