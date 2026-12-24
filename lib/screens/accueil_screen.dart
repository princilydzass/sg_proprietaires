import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';
import '../ui/sg_ui.dart';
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
    final pages = [
      _Tableau(proprietaire: p),
      BiensScreen(proprietaire: p),
      PaiementsScreen(proprietaire: p),
      ProfilScreen(proprietaire: p),
    ];
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _onglet, children: pages),
      bottomNavigationBar: SgNavFlottante(
        index: _onglet,
        accent: SG.bordeaux,
        onTap: (i) => setState(() => _onglet = i),
        items: const [
          SgNavItem(Icons.home_rounded, 'Accueil'),
          SgNavItem(Icons.apartment_rounded, 'Mes biens'),
          SgNavItem(Icons.account_balance_wallet_outlined, 'Versements'),
          SgNavItem(Icons.person_outline_rounded, 'Profil'),
        ],
      ),
    );
  }
}

class _Tableau extends StatelessWidget {
  final Proprietaire proprietaire;
  const _Tableau({required this.proprietaire});

  void _aller(BuildContext context, Widget ecran) => Navigator.push(context, MaterialPageRoute(builder: (_) => ecran));

  String _court(num v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1).replaceAll('.', ',')} M';
    if (v.abs() >= 1000) return '${(v / 1000).round()} k';
    return '${v.round()}';
  }

  @override
  Widget build(BuildContext context) {
    final p = proprietaire;
    final db = FirebaseFirestore.instance;
    return StreamBuilder<QuerySnapshot>(
      stream: db.collection('soldesGestion').where('proprietaireId', isEqualTo: p.code).snapshots(),
      builder: (context, soldeSnap) {
        final soldes = soldeSnap.hasData ? recents(soldeSnap.data!.docs, ['dateMiseAJour', 'dateCreation']) : <QueryDocumentSnapshot>[];
        final s = soldes.isEmpty ? null : soldes.first.data() as Map<String, dynamic>;
        final net = (s?['netAReverser'] ?? 0) as num;
        final verse = (s?['totalVerse'] ?? 0) as num;
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            // En-tête sombre avec motifs
            ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
              child: Container(
                color: SG.nuit,
                padding: EdgeInsets.fromLTRB(22, MediaQuery.of(context).padding.top + 20, 22, 70),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: -22, right: -22, top: -80, bottom: -70, child: SgMotifs(couleur: Colors.white.withValues(alpha: 0.09))),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Espace propriétaire', style: TextStyle(color: Color(0xFFa9b6cc), fontSize: 13)),
                          const SizedBox(height: 2),
                          Text(p.nom, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                        ]),
                      ),
                      StreamBuilder<QuerySnapshot>(
                        stream: db
                            .collection('notificationsProprietaires')
                            .where('proprietaireId', isEqualTo: p.code)
                            .where('statut', isEqualTo: 'Non lu')
                            .snapshots(),
                        builder: (context, n) {
                          final nonLus = n.data?.docs.length ?? 0;
                          if (n.hasData) BadgeService.mettreAJour(nonLus);
                          return Material(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _aller(context, NotificationsScreen(proprietaire: p)),
                              child: SizedBox(
                                width: 44,
                                height: 44,
                                child: Badge(
                                  isLabelVisible: nonLus > 0,
                                  label: Text('$nonLus'),
                                  backgroundColor: SG.bordeaux,
                                  child: const Icon(Icons.notifications_none_rounded, color: Colors.white, semanticLabel: 'Notifications'),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ]),
                    const SizedBox(height: 26),
                    Text(s == null ? 'Solde de gestion' : 'Reste à percevoir · ${s['periode'] ?? s['mois'] ?? ''}',
                        style: const TextStyle(color: Color(0xFFa9b6cc), fontSize: 13)),
                    const SizedBox(height: 4),
                    Text.rich(TextSpan(children: [
                      TextSpan(text: fcfa(net - verse).replaceAll(' FCFA', '')),
                      const TextSpan(text: ' FCFA', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFFa9b6cc))),
                    ]), style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                  ]),
                ]),
              ),
            ),

            // Carte de chiffres qui chevauche l'en-tête
            Transform.translate(
              offset: const Offset(0, -46),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 22),
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: SG.nuit.withValues(alpha: 0.1), blurRadius: 30, offset: const Offset(0, 10))],
                ),
                child: StreamBuilder<QuerySnapshot>(
                  stream: db.collection('biens').where('proprietaireId', isEqualTo: p.code).snapshots(),
                  builder: (context, b) => Row(children: [
                    _Chiffre('${b.data?.docs.length ?? '…'}', 'Biens', SG.bleu),
                    Container(width: 1, height: 36, color: SG.trait),
                    _Chiffre(_court(net), 'Net du mois', SG.bleu),
                    Container(width: 1, height: 36, color: SG.trait),
                    _Chiffre(_court(verse), 'Déjà versé', SG.vert),
                  ]),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 120),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Transform.translate(
                  offset: const Offset(0, -24),
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.45,
                    children: [
                      _Tuile(Icons.apartment_rounded, 'Mes biens', SG.bleu, SG.bleuClair, () => _aller(context, BiensScreen(proprietaire: p))),
                      _Tuile(Icons.account_balance_wallet_outlined, 'Versements', SG.vert, SG.vertClair, () => _aller(context, PaiementsScreen(proprietaire: p))),
                      _Tuile(Icons.description_outlined, 'Relevés', SG.bordeaux, SG.bordeauxClair, () => _aller(context, RelevesScreen(proprietaire: p))),
                      _Tuile(Icons.chat_bubble_outline_rounded, 'Réclamations', const Color(0xFFc2410c), const Color(0xFFfff3e6),
                          () => _aller(context, ReclamationsScreen(proprietaire: p))),
                    ],
                  ),
                ),
                Row(children: [
                  const Expanded(child: Text('Derniers versements', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SG.texte))),
                  TextButton(onPressed: () => _aller(context, PaiementsScreen(proprietaire: p)), child: const Text('Tout voir')),
                ]),
                StreamBuilder<QuerySnapshot>(
                  stream: db.collection('operationsGestion').where('proprietaireId', isEqualTo: p.code).snapshots(),
                  builder: (context, v) {
                    final docs = recents(
                      (v.data?.docs ?? []).where((d) => (d.data() as Map<String, dynamic>)['type'] == 'versement').toList(),
                      ['dateOperation', 'dateCreation'],
                    ).take(3).toList();
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: SG.carte(),
                      child: docs.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(child: Text('Aucun versement pour le moment', style: TextStyle(color: SG.gris))),
                            )
                          : Column(children: [
                              for (var i = 0; i < docs.length; i++)
                                Builder(builder: (_) {
                                  final d = docs[i].data() as Map<String, dynamic>;
                                  return SgLigne(
                                    icone: Icons.south_west_rounded,
                                    couleur: SG.vert,
                                    fondIcone: SG.vertClair,
                                    titre: 'Versement ${d['periode'] ?? d['mois'] ?? ''}',
                                    sousTitre: [if ((d['mode'] ?? '').toString().isNotEmpty) d['mode'], dateFr(d['dateOperation'] ?? d['dateCreation'])]
                                        .join(' · '),
                                    separateur: i < docs.length - 1,
                                    fin: Text('+ ${fcfa(d['montant']).replaceAll(' FCFA', '')}',
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: SG.vert)),
                                  );
                                }),
                            ]),
                    );
                  },
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => _contacter(context),
                  icon: const Icon(Icons.support_agent_rounded),
                  label: const Text("Contacter l'agence"),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    foregroundColor: SG.bleu,
                    side: const BorderSide(color: Color(0xFFdfe4ec)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ]),
            ),
          ],
        );
      },
    );
  }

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

class _Chiffre extends StatelessWidget {
  final String valeur, libelle;
  final Color couleur;
  const _Chiffre(this.valeur, this.libelle, this.couleur);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          Text(valeur, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: couleur)),
          const SizedBox(height: 2),
          Text(libelle, style: const TextStyle(fontSize: 12, color: SG.gris)),
        ]),
      );
}

class _Tuile extends StatelessWidget {
  final IconData icone;
  final String titre;
  final Color couleur, fond;
  final VoidCallback onTap;
  const _Tuile(this.icone, this.titre, this.couleur, this.fond, this.onTap);

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(14)),
                child: Icon(icone, color: couleur, size: 21),
              ),
              Text(titre, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: SG.texte)),
            ]),
          ),
        ),
      );
}
