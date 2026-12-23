import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/session_service.dart';
import '../services/badge_service.dart';

/// Cloche : messages de l'agence (notificationsProprietaires)
class NotificationsScreen extends StatelessWidget {
  final Proprietaire proprietaire;
  const NotificationsScreen({super.key, required this.proprietaire});

  Future<void> _toutLire(List<QueryDocumentSnapshot> docs) async {
    final batch = FirebaseFirestore.instance.batch();
    for (final d in docs) {
      if ((d.data() as Map<String, dynamic>)['statut'] != 'Lu') batch.update(d.reference, {'statut': 'Lu'});
    }
    await batch.commit();
    await BadgeService.toutEffacer();
  }

  (IconData, Color) _style(String type) {
    switch (type) {
      case 'versement':
        return (Icons.payments, const Color(0xFF16a34a));
      case 'rendez_vous':
        return (Icons.event, const Color(0xFF7c3aed));
      default:
        return (Icons.info, bleuSG);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications'), automaticallyImplyLeading: false),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('notificationsProprietaires')
            .where('proprietaireId', isEqualTo: proprietaire.code)
            .snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return videSG(Icons.error_outline, 'Erreur de chargement');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = recents(snap.data!.docs);
          if (docs.isEmpty) return videSG(Icons.notifications_none, 'Aucune notification');
          final nonLus = docs.where((d) => (d.data() as Map<String, dynamic>)['statut'] != 'Lu').length;
          return Column(children: [
            if (nonLus > 0)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _toutLire(docs),
                  icon: const Icon(Icons.done_all),
                  label: Text('Tout marquer comme lu ($nonLus)'),
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final doc = docs[i];
                  final d = doc.data() as Map<String, dynamic>;
                  final nonLu = d['statut'] != 'Lu';
                  final (icone, couleur) = _style((d['type'] ?? '').toString());
                  return Dismissible(
                    key: ValueKey(doc.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      color: Colors.red.shade100,
                      child: const Icon(Icons.delete, color: Colors.red),
                    ),
                    onDismissed: (_) => doc.reference.delete(),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: carteSG(bord: nonLu ? bleuSG : null),
                      child: ListTile(
                        leading: CircleAvatar(backgroundColor: couleur.withValues(alpha: 0.12), child: Icon(icone, color: couleur)),
                        title: Text((d['titre'] ?? '').toString(),
                            style: TextStyle(fontWeight: nonLu ? FontWeight.bold : FontWeight.w500)),
                        subtitle: Text('${d['message'] ?? ''}\n${dateFr(d['dateCreation'] ?? d['date'])}'),
                        isThreeLine: true,
                        onTap: nonLu ? () => doc.reference.update({'statut': 'Lu'}) : null,
                      ),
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
