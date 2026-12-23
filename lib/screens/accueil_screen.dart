import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';
import '../services/session_service.dart';
import '../services/badge_service.dart';
import 'biens_screen.dart';
import 'paiements_screen.dart';
import 'releves_screen.dart';
import 'reclamations_screen.dart';
import 'notifications_screen.dart';
import 'profil_screen.dart';

class AccueilScreen extends StatefulWidget {
  final Proprietaire proprietaire;
  const AccueilScreen({super.key, required this.proprietaire});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  int _onglet = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.proprietaire;
    final pages = [_Tableau(proprietaire: p), NotificationsScreen(proprietaire: p), ProfilScreen(proprietaire: p)];
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('notificationsProprietaires')
          .where('proprietaireId', isEqualTo: p.code)
          .where('statut', isEqualTo: 'Non lu')
          .snapshots(),
      builder: (context, snap) {
        final nonLus = snap.data?.docs.length ?? 0;
        if (snap.hasData) BadgeService.mettreAJour(nonLus);
        return Scaffold(
          body: IndexedStack(index: _onglet, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _onglet,
            onDestinationSelected: (i) => setState(() => _onglet = i),
            destinations: [
              const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Accueil'),
              NavigationDestination(
                icon: Badge(isLabelVisible: nonLus > 0, label: Text('$nonLus'), child: const Icon(Icons.notifications_outlined)),
                selectedIcon: Badge(isLabelVisible: nonLus > 0, label: Text('$nonLus'), child: const Icon(Icons.notifications)),
                label: 'Notifications',
              ),
              const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
            ],
          ),
        );
      },
    );
  }
}

class _Tableau extends StatelessWidget {
  final Proprietaire proprietaire;
  const _Tableau({required this.proprietaire});

  void _aller(BuildContext context, Widget ecran) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => ecran));

  @override
  Widget build(BuildContext context) {
    final p = proprietaire;
    final db = FirebaseFirestore.instance;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // En-tête
          Container(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 28),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [bleuSG, Color(0xFF1e5bb8)]),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset('assets/images/app_icon.jpg', width: 54, height: 54, fit: BoxFit.cover),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Bonjour,', style: TextStyle(color: Colors.white70)),
                  Text(p.nom, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(p.code, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ]),
              ),
            ]),
          ),
          // Solde de gestion (dernière période)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: StreamBuilder<QuerySnapshot>(
              stream: db.collection('soldesGestion').where('proprietaireId', isEqualTo: p.code).snapshots(),
              builder: (context, snap) {
                final docs = snap.hasData ? recents(snap.data!.docs, ['dateMiseAJour', 'dateCreation']) : <QueryDocumentSnapshot>[];
                final d = docs.isEmpty ? null : docs.first.data() as Map<String, dynamic>;
                final net = (d?['netAReverser'] ?? 0) as num;
                final verse = (d?['totalVerse'] ?? 0) as num;
                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: carteSG(),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Icon(Icons.account_balance_wallet, color: bordeauxSG),
                      const SizedBox(width: 8),
                      Text(d == null ? 'Solde de gestion' : 'Solde de gestion • ${d['periode'] ?? d['mois'] ?? ''}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 14),
                    if (d == null)
                      Text('Aucun relevé pour le moment', style: TextStyle(color: Colors.grey.shade600))
                    else ...[
                      _ligne('Net à reverser', fcfa(net)),
                      _ligne('Déjà versé', fcfa(verse)),
                      const Divider(),
                      _ligne('Reste à percevoir', fcfa(net - verse), gras: true),
                    ],
                  ]),
                );
              },
            ),
          ),
          // Nombre de biens
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: StreamBuilder<QuerySnapshot>(
              stream: db.collection('biens').where('proprietaireId', isEqualTo: p.code).snapshots(),
              builder: (context, snap) => Container(
                padding: const EdgeInsets.all(16),
                decoration: carteSG(),
                child: Row(children: [
                  const CircleAvatar(backgroundColor: Color(0xFFdbeafe), child: Icon(Icons.apartment, color: bleuSG)),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Mes biens confiés', style: TextStyle(fontWeight: FontWeight.w600))),
                  Text('${snap.data?.docs.length ?? '…'}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: bleuSG)),
                ]),
              ),
            ),
          ),
          // Accès rapides
          Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.25,
              children: [
                _Carte(Icons.apartment, 'Mes biens', bleuSG, () => _aller(context, BiensScreen(proprietaire: p))),
                _Carte(Icons.payments, 'Paiements reçus', const Color(0xFF16a34a), () => _aller(context, PaiementsScreen(proprietaire: p))),
                _Carte(Icons.picture_as_pdf, 'Mes relevés', bordeauxSG, () => _aller(context, RelevesScreen(proprietaire: p))),
                _Carte(Icons.report_problem, 'Réclamations', const Color(0xFFea580c), () => _aller(context, ReclamationsScreen(proprietaire: p))),
                _Carte(Icons.support_agent, 'Contacter l\'agence', const Color(0xFF7c3aed), () => _contacter(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ligne(String a, String b, {bool gras = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(a, style: TextStyle(color: Colors.grey.shade700))),
          Text(b, style: TextStyle(fontWeight: gras ? FontWeight.bold : FontWeight.w600, color: gras ? bleuSG : null, fontSize: gras ? 17 : 14)),
        ]),
      );

  void _contacter(BuildContext context) {
    Future<void> lancer(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Contacter l\'agence', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            ListTile(leading: const Icon(Icons.phone, color: bleuSG), title: const Text('Appeler (1) 06 709 55 24'), onTap: () => lancer('tel:+242067095524')),
            ListTile(leading: const Icon(Icons.phone, color: bleuSG), title: const Text('Appeler (2) 06 709 55 25'), onTap: () => lancer('tel:+242067095525')),
            ListTile(leading: const Icon(Icons.chat, color: Color(0xFF16a34a)), title: const Text('WhatsApp (1)'), onTap: () => lancer('https://wa.me/242067095524')),
            ListTile(leading: const Icon(Icons.chat, color: Color(0xFF16a34a)), title: const Text('WhatsApp (2)'), onTap: () => lancer('https://wa.me/242067095525')),
          ]),
        ),
      ),
    );
  }
}

class _Carte extends StatelessWidget {
  final IconData icone;
  final String titre;
  final Color couleur;
  final VoidCallback onTap;
  const _Carte(this.icone, this.titre, this.couleur, this.onTap);

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: carteSG(),
          padding: const EdgeInsets.all(12),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            CircleAvatar(radius: 24, backgroundColor: couleur.withValues(alpha: 0.12), child: Icon(icone, color: couleur, size: 26)),
            const SizedBox(height: 10),
            Text(titre, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
          ]),
        ),
      );
}
