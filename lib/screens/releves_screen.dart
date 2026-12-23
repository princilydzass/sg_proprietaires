import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';
import '../services/session_service.dart';

/// Relevés de gestion envoyés par l'agence (relevesProprietaires)
class RelevesScreen extends StatelessWidget {
  final Proprietaire proprietaire;
  const RelevesScreen({super.key, required this.proprietaire});

  Future<void> _ouvrir(BuildContext context, String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d\'ouvrir le relevé')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes relevés')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('relevesProprietaires')
            .where('proprietaireId', isEqualTo: proprietaire.code)
            .snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return videSG(Icons.error_outline, 'Erreur de chargement');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = recents(snap.data!.docs);
          if (docs.isEmpty) return videSG(Icons.picture_as_pdf_outlined, 'Aucun relevé pour le moment');
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              final url = (d['urlPdf'] ?? '').toString();
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: carteSG(),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFfee2e2),
                    child: Icon(Icons.picture_as_pdf, color: Color(0xFFdc2626)),
                  ),
                  title: Text('Relevé ${d['mois'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Solde : ${fcfa(d['soldeFinal'])}\nReçu le ${dateFr(d['dateCreation'])}'),
                  isThreeLine: true,
                  trailing: const Icon(Icons.open_in_new, color: bleuSG),
                  onTap: url.isEmpty ? null : () => _ouvrir(context, url),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
