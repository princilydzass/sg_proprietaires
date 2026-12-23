import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/session_service.dart';

/// Réclamations du propriétaire vers l'agence (reclamationsProprietaires), réponse visible ici
class ReclamationsScreen extends StatelessWidget {
  final Proprietaire proprietaire;
  const ReclamationsScreen({super.key, required this.proprietaire});

  void _nouvelle(BuildContext context) {
    final objet = TextEditingController();
    final message = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Nouvelle réclamation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(controller: objet, decoration: const InputDecoration(labelText: 'Objet', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(
            controller: message,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Votre message', border: OutlineInputBorder(), alignLabelWithHint: true),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: bleuSG, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(48)),
            icon: const Icon(Icons.send),
            label: const Text('Envoyer'),
            onPressed: () async {
              if (objet.text.trim().isEmpty || message.text.trim().isEmpty) return;
              await FirebaseFirestore.instance.collection('reclamationsProprietaires').add({
                'proprietaireId': proprietaire.code,
                'nomProprietaire': proprietaire.nom,
                'telephone': proprietaire.telephone,
                'objet': objet.text.trim(),
                'message': message.text.trim(),
                'luAgence': false,
                'statut': 'En attente',
                'dateCreation': FieldValue.serverTimestamp(),
              });
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Réclamation envoyée à l\'agence')));
              }
            },
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Réclamations')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: bordeauxSG,
        foregroundColor: Colors.white,
        onPressed: () => _nouvelle(context),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reclamationsProprietaires')
            .where('proprietaireId', isEqualTo: proprietaire.code)
            .snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return videSG(Icons.error_outline, 'Erreur de chargement');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = recents(snap.data!.docs);
          if (docs.isEmpty) return videSG(Icons.forum_outlined, 'Aucune réclamation.\nAppuyez sur « Nouvelle » pour écrire à l\'agence.');
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              final reponse = (d['reponse'] ?? '').toString();
              final repondu = reponse.isNotEmpty;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: carteSG(),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text((d['objet'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: repondu ? const Color(0xFFdcfce7) : const Color(0xFFffedd5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(repondu ? 'Répondu' : (d['luAgence'] == true ? 'Lu par l\'agence' : 'En attente'),
                          style: TextStyle(fontSize: 11, color: repondu ? const Color(0xFF15803d) : const Color(0xFFc2410c))),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text(dateFr(d['dateCreation']), style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  const SizedBox(height: 8),
                  Text((d['message'] ?? '').toString()),
                  if (repondu) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: const Color(0xFFeff6ff), borderRadius: BorderRadius.circular(10)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Réponse de l\'agence', style: TextStyle(fontWeight: FontWeight.bold, color: bleuSG, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(reponse),
                      ]),
                    ),
                  ],
                ]),
              );
            },
          );
        },
      ),
    );
  }
}
