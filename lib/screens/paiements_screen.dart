import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/session_service.dart';

/// Versements de l'agence au propriétaire (operationsGestion, type « versement »).
/// Les paiements des locataires ne sont jamais affichés ici.
class PaiementsScreen extends StatelessWidget {
  final Proprietaire proprietaire;
  const PaiementsScreen({super.key, required this.proprietaire});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paiements reçus')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('operationsGestion')
            .where('proprietaireId', isEqualTo: proprietaire.code)
            .snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return videSG(Icons.error_outline, 'Erreur de chargement');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = recents(
            snap.data!.docs.where((d) => (d.data() as Map<String, dynamic>)['type'] == 'versement').toList(),
            ['dateOperation', 'dateCreation'],
          );
          final total = docs.fold<num>(0, (s, d) => s + (((d.data() as Map<String, dynamic>)['montant'] ?? 0) as num));
          return Column(children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF16a34a), Color(0xFF15803d)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(children: [
                const Text('Total reçu de l\'agence', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                Text(fcfa(total), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                Text('${docs.length} versement(s)', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
            Expanded(
              child: docs.isEmpty
                  ? videSG(Icons.payments_outlined, 'Aucun versement pour le moment')
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: docs.length,
                      itemBuilder: (context, i) {
                        final d = docs[i].data() as Map<String, dynamic>;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: carteSG(),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFdcfce7),
                              child: Icon(Icons.south_west, color: Color(0xFF16a34a)),
                            ),
                            title: Text(fcfa(d['montant']), style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text([
                              if ((d['periode'] ?? '').toString().isNotEmpty) 'Période : ${d['periode']}',
                              if ((d['mode'] ?? '').toString().isNotEmpty) 'Mode : ${d['mode']}',
                            ].join('\n')),
                            trailing: Text(dateFr(d['dateOperation'] ?? d['dateCreation']),
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                          ),
                        );
                      },
                    ),
            ),
          ]);
        },
      ),
    );
  }
}
