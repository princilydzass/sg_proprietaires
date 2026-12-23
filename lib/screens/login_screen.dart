import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/session_service.dart';
import '../services/notification_service.dart';
import 'accueil_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _tel = TextEditingController();
  final _code = TextEditingController();
  bool _chargement = false, _masquer = true, _resterConnecte = true;

  void _erreur(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: Colors.red));
  }

  Proprietaire _depuis(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Proprietaire(
      docId: doc.id,
      code: (d['codeProprietaire'] ?? doc.id).toString(),
      nom: (d['nom'] ?? '').toString(),
      telephone: (d['telephone'] ?? '').toString(),
    );
  }

  Future<void> _ouvrir(Proprietaire p) async {
    await NotificationService.initialize(p.docId);
    if (_resterConnecte) await SessionService.enregistrer(p);
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AccueilScreen(proprietaire: p)));
  }

  Future<void> _connexion() async {
    final telephone = _tel.text.trim();
    final code = _code.text.trim();
    if (telephone.isEmpty || code.isEmpty) {
      _erreur('Saisissez votre téléphone et votre code');
      return;
    }
    setState(() => _chargement = true);
    try {
      // 1. Connexion sécurisée : compte créé par l'agence (téléphone + code)
      final chiffres = telephone.replaceAll(RegExp(r'[^0-9]'), '');
      try {
        final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: '$chiffres@proprietaire.sgconsultingimmo.app',
          password: '$code#SG',
        );
        final doc = await FirebaseFirestore.instance.collection('proprietaires').doc(cred.user!.uid).get();
        if (doc.exists && ((doc.data()?['statut'] ?? 'actif') == 'actif')) {
          await _ouvrir(_depuis(doc));
          return;
        }
        await FirebaseAuth.instance.signOut();
      } on FirebaseAuthException catch (_) {
        // Compte pas encore créé : ancienne vérification
      }

      // 2. Ancienne vérification (période de transition)
      final q = await FirebaseFirestore.instance
          .collection('proprietaires')
          .where('telephone', isEqualTo: telephone)
          .limit(1)
          .get();
      if (q.docs.isEmpty) {
        _erreur('Numéro de téléphone introuvable');
      } else if ((q.docs.first.data()['motDePasse'] ?? '').toString() != code) {
        _erreur('Code incorrect');
      } else if ((q.docs.first.data()['statut'] ?? 'actif') != 'actif') {
        _erreur('Compte désactivé, contactez l\'agence');
      } else {
        await _ouvrir(_depuis(q.docs.first));
        return;
      }
    } catch (e) {
      _erreur('Erreur de connexion : $e');
    }
    if (mounted) setState(() => _chargement = false);
  }

  InputDecoration _champ(String label, IconData icone) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icone, color: bleuSG),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: bleuSG, width: 2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset('assets/images/app_icon.jpg', width: 110, height: 110, fit: BoxFit.cover),
                ),
                const SizedBox(height: 18),
                const Text('SG Consulting Immo',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: bleuSG)),
                const SizedBox(height: 4),
                const Text('Espace propriétaire', style: TextStyle(fontSize: 15, color: bordeauxSG)),
                const SizedBox(height: 36),
                TextField(
                  controller: _tel,
                  keyboardType: TextInputType.phone,
                  decoration: _champ('Numéro de téléphone', Icons.phone),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _code,
                  obscureText: _masquer,
                  decoration: _champ('Code d\'accès', Icons.lock).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(_masquer ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _masquer = !_masquer),
                    ),
                  ),
                  onSubmitted: (_) => _connexion(),
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  value: _resterConnecte,
                  onChanged: (v) => setState(() => _resterConnecte = v ?? true),
                  title: const Text('Rester connecté', style: TextStyle(fontSize: 14)),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeColor: bleuSG,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _chargement ? null : _connexion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: bleuSG,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _chargement
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Se connecter', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Code oublié ? Contactez l\'agence.', style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
