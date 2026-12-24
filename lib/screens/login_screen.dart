import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../ui/sg_ui.dart';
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

  InputDecoration _champ(String indice, {Widget? suffixe}) => InputDecoration(
        hintText: indice,
        filled: true,
        fillColor: const Color(0xFFf7f9fc),
        suffixIcon: suffixe,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFdfe4ec), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SG.bleu, width: 1.5),
        ),
      );

  Widget _libelle(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: SG.texte)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
              child: Container(
                height: 300,
                color: SG.nuit,
                child: Stack(children: [
                  Positioned.fill(child: SgMotifs(couleur: Colors.white.withValues(alpha: 0.09))),
                  Positioned(
                    right: -110,
                    bottom: -150,
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: SG.bordeaux),
                    ),
                  ),
                  const Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      SgLogo(taille: 76),
                      SizedBox(height: 14),
                      Text('SG Consulting Immo', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                      SizedBox(height: 2),
                      Text('Espace propriétaire', style: TextStyle(color: Color(0xFFa9b6cc), fontSize: 13)),
                    ]),
                  ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 32, 26, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Bon retour',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: SG.texte, letterSpacing: -0.3)),
                  const SizedBox(height: 6),
                  const Text("Connectez-vous avec le numéro et le code remis par l'agence.",
                      style: TextStyle(fontSize: 14, color: SG.gris)),
                  const SizedBox(height: 24),
                  _libelle('Téléphone'),
                  TextField(controller: _tel, keyboardType: TextInputType.phone, decoration: _champ('06 000 00 00')),
                  const SizedBox(height: 18),
                  _libelle("Code d'accès"),
                  TextField(
                    controller: _code,
                    obscureText: _masquer,
                    onSubmitted: (_) => _connexion(),
                    decoration: _champ(
                      '••••••',
                      suffixe: IconButton(
                        tooltip: _masquer ? 'Afficher le code' : 'Masquer le code',
                        icon: Icon(_masquer ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: SG.gris),
                        onPressed: () => setState(() => _masquer = !_masquer),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    value: _resterConnecte,
                    onChanged: (v) => setState(() => _resterConnecte = v ?? true),
                    title: const Text('Rester connecté', style: TextStyle(fontSize: 14)),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: SG.bleu,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _chargement ? null : _connexion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SG.bleu,
                        foregroundColor: Colors.white,
                        elevation: 6,
                        shadowColor: SG.bleu.withValues(alpha: 0.4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: _chargement
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                          : const Text('Se connecter', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text("Code oublié ? Contactez l'agence.",
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: SG.gris)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
