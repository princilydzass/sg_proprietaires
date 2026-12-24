import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/session_service.dart';

class BiensScreen extends StatelessWidget {
  final Proprietaire proprietaire;
  const BiensScreen({super.key, required this.proprietaire});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes biens')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('biens').where('proprietaireId', isEqualTo: proprietaire.code).snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return videSG(Icons.error_outline, 'Erreur de chargement');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) return videSG(Icons.apartment, 'Aucun bien enregistré à votre nom');
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              final photo = (d['photoUrl'] ?? '').toString();
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: carteSG(),
                clipBehavior: Clip.antiAlias,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (photo.startsWith('http'))
                    Image.network(photo, height: 160, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(
                          child: Text((d['adresse'] ?? d['codeBien'] ?? 'Bien').toString(),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFFdbeafe), borderRadius: BorderRadius.circular(20)),
                          child: Text((d['codeBien'] ?? docs[i].id).toString(), style: const TextStyle(color: bleuSG, fontSize: 12)),
                        ),
                      ]),
                      const SizedBox(height: 8),
                      if ((d['typeBien'] ?? '').toString().isNotEmpty) _info(Icons.home_work, d['typeBien']),
                      if ((d['site'] ?? '').toString().isNotEmpty) _info(Icons.location_on, d['site']),
                      if ((d['typeMandat'] ?? '').toString().isNotEmpty) _info(Icons.assignment, 'Mandat : ${d['typeMandat']}'),
                      if (d['loyer'] != null) _info(Icons.payments, 'Loyer : ${fcfa(d['loyer'])}'),
                    ]),
                  ),
                ]),
              );
            },
          );
        },
      ),
    );
  }

  Widget _info(IconData i, dynamic t) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(children: [
          Icon(i, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 6),
          Expanded(child: Text('$t', style: TextStyle(color: Colors.grey.shade800))),
        ]),
      );
}
