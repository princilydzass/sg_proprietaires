import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/session_service.dart';
import '../services/badge_service.dart';
import 'login_screen.dart';

class ProfilScreen extends StatelessWidget {
  final Proprietaire proprietaire;
  const ProfilScreen({super.key, required this.proprietaire});

  void _changerCode(BuildContext context) {
    final ancien = TextEditingController();
    final nouveau = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Changer mon code'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: ancien, obscureText: true, decoration: const InputDecoration(labelText: 'Code actuel')),
          TextField(controller: nouveau, obscureText: true, decoration: const InputDecoration(labelText: 'Nouveau code (4 caractères min.)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              final ref = FirebaseFirestore.instance.collection('proprietaires').doc(proprietaire.docId);
              final doc = await ref.get();
              String msg;
              if ((doc.data()?['motDePasse'] ?? '').toString() != ancien.text.trim()) {
                msg = 'Code actuel incorrect';
              } else if (nouveau.text.trim().length < 4) {
                msg = 'Le nouveau code est trop court';
              } else {
                await ref.update({'motDePasse': nouveau.text.trim()});
                try {
                  await FirebaseAuth.instance.currentUser?.updatePassword('${nouveau.text.trim()}#SG');
                } catch (_) {}
                msg = 'Code modifié';
                if (ctx.mounted) Navigator.pop(ctx);
              }
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }

  Future<void> _deconnexion(BuildContext context) async {
    try {
      await FirebaseFirestore.instance.collection('proprietaires').doc(proprietaire.docId).update({'fcmToken': ''});
    } catch (_) {}
    await FirebaseAuth.instance.signOut();
    await SessionService.effacer();
    await BadgeService.toutEffacer();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil'), automaticallyImplyLeading: false),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('proprietaires').doc(proprietaire.docId).snapshots(),
        builder: (context, snap) {
          final d = (snap.data?.data() as Map<String, dynamic>?) ?? {};
          Widget ligne(IconData i, String l, dynamic v) => ListTile(
                leading: Icon(i, color: bleuSG),
                title: Text(l, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                subtitle: Text((v ?? '').toString().isEmpty ? '—' : v.toString(),
                    style: const TextStyle(fontSize: 15, color: Colors.black87)),
              );
          return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 110), children: [
            const SizedBox(height: 8),
            const Center(
              child: CircleAvatar(radius: 42, backgroundColor: bleuSG, child: Icon(Icons.person, size: 46, color: Colors.white)),
            ),
            const SizedBox(height: 12),
            Center(child: Text((d['nom'] ?? proprietaire.nom).toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
            Center(child: Text(proprietaire.code, style: TextStyle(color: Colors.grey.shade600))),
            const SizedBox(height: 18),
            Container(
              decoration: carteSG(),
              child: Column(children: [
                ligne(Icons.phone, 'Téléphone', d['telephone'] ?? proprietaire.telephone),
                ligne(Icons.email, 'E-mail', d['email']),
                ligne(Icons.location_on, 'Adresse', d['adresse']),
                ligne(Icons.location_city, 'Ville', d['ville']),
              ]),
            ),
            const SizedBox(height: 18),
            Container(
              decoration: carteSG(),
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.lock_reset, color: bleuSG),
                  title: const Text('Changer mon code'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _changerCode(context),
                ),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text('Se déconnecter', style: TextStyle(color: Colors.red)),
                  onTap: () => _deconnexion(context),
                ),
              ]),
            ),
            const SizedBox(height: 24),
            Center(child: Text('SG Consulting Immo • Brazzaville', style: TextStyle(color: Colors.grey.shade500, fontSize: 12))),
          ]);
        },
      ),
    );
  }
}
