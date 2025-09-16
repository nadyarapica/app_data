import 'package:flutter/material.dart';
import '../models/identitas.dart';

class DetailScreen extends StatelessWidget {
  final Identitas identitas;

  const DetailScreen({super.key, required this.identitas});

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.blueAccent, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black, fontSize: 16),
                children: [
                  TextSpan(
                    text: "$label: ",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent,
                    ),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(identitas.namaLengkap),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(Icons.badge, "NISN", identitas.nisn),
            _buildDetailRow(Icons.person, "Nama Lengkap", identitas.namaLengkap),
            _buildDetailRow(Icons.wc, "Jenis Kelamin", identitas.jenisKelamin),
            _buildDetailRow(Icons.account_balance, "Agama", identitas.agama),
            _buildDetailRow(Icons.location_city, "Tempat Lahir", identitas.tempatLahir),
            _buildDetailRow(Icons.calendar_today, "Tanggal Lahir", identitas.tanggalLahir),
            _buildDetailRow(Icons.phone, "No. Telp", identitas.noHp),
            _buildDetailRow(Icons.credit_card, "NIK", identitas.nik),
            _buildDetailRow(Icons.home, "Alamat",
                "${identitas.jalan}, RT/RW ${identitas.rtRw}, ${identitas.dusun}, ${identitas.desa}, "
                "${identitas.kecamatan}, ${identitas.kabupaten}, ${identitas.provinsi}, ${identitas.kodePos}"),
            _buildDetailRow(Icons.male, "Nama Ayah", identitas.namaAyah),
          ],
        ),
      ),
    );
  }
}
