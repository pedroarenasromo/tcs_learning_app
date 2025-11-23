import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final CollectionReference cursos =
      FirebaseFirestore.instance.collection('cursos');

  final TextEditingController _nombreCtrl = TextEditingController();
  final TextEditingController _descripcionCtrl = TextEditingController();

  void _create() async {
    final nombre = _nombreCtrl.text.trim();
    final descripcion = _descripcionCtrl.text.trim();

    if (nombre.isEmpty) return;

    await cursos.add({
      'nombre': nombre,
      'descripcion': descripcion,
      'nivel': 'Básico',
      'fecha': Timestamp.now(),
    });

    _nombreCtrl.clear();
    _descripcionCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cursos - TCS Learning (Demo)')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
                controller: _nombreCtrl,
                decoration:
                    const InputDecoration(labelText: 'Nombre del curso')),
            TextField(
                controller: _descripcionCtrl,
                decoration:
                    const InputDecoration(labelText: 'Descripción')),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _create, child: const Text("Agregar")),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream:
                    cursos.orderBy('fecha', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;

                      return ListTile(
                        title: Text(data["nombre"] ?? ""),
                        subtitle: Text(data["descripcion"] ?? ""),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}