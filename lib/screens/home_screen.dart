import 'package:flutter/material.dart';
import '../data/identitas_data.dart';
import '../widgets/identitas_card.dart';
import 'create_screen.dart';
import 'edit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
      body: ListView.builder(
        itemCount: IdentitasData.daftar.length,
        itemBuilder: (context, index) {
          final identitas = IdentitasData.daftar[index];
          return IdentitasCard(
            identitas: identitas,
            onEdit: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditScreen(
                    identitas: identitas,
                    index: index,
                  ),
                ),
              );
              setState(() {}); // refresh setelah edit
            },
            onDelete: () {
              setState(() {
                IdentitasData.daftar.removeAt(index);
              });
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
          setState(() {}); // refresh setelah create
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
