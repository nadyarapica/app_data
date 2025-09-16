import 'package:flutter/material.dart';
import '../models/identitas.dart';
import '../screens/detail_screen.dart';

class IdentitasCard extends StatelessWidget {
  final Identitas identitas;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const IdentitasCard({
    super.key,
    required this.identitas,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 4,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: const CircleAvatar(
          backgroundColor: Colors.blueAccent,
          child: Icon(Icons.person, color: Colors.white),
        ),
        title: Text(
          identitas.namaLengkap,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.blueAccent,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.badge, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text("NISN: ${identitas.nisn}"),
            ]),
            Row(children: [
              const Icon(Icons.wc, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text("JK: ${identitas.jenisKelamin}"),
            ]),
            Row(children: [
              const Icon(Icons.account_balance, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text("Agama: ${identitas.agama}"),
            ]),
            Row(children: [
              const Icon(Icons.phone, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text("Telp: ${identitas.noHp}"),
            ]),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.orange),
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailScreen(identitas: identitas),
            ),
          );
        },
      ),
    );
  }
}
