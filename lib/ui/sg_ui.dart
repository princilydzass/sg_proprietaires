import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';

/// Charte SG Consulting Immo (identique dans les deux applis)
class SG {
  SG._();
  static const bleu = Color(0xFF0c428b);
  static const bleuFonce = Color(0xFF082f63);
  static const bordeaux = Color(0xFF8b1a2b);
  static const nuit = Color(0xFF0f1b2d);
  static const fond = Color(0xFFf4f6fa);
  static const texte = Color(0xFF0f1b2d);
  static const gris = Color(0xFF5b6576);
  static const trait = Color(0xFFeef1f6);
  static const vert = Color(0xFF15803d);
  static const vertClair = Color(0xFFe7f6ee);
  static const bleuClair = Color(0xFFe8eef8);
  static const bordeauxClair = Color(0xFFfbeaec);

  static List<BoxShadow> ombre = [
    BoxShadow(color: const Color(0xFF0f1b2d).withValues(alpha: 0.06), blurRadius: 4, offset: const Offset(0, 1)),
  ];

  static BoxDecoration carte({double rayon = 20}) =>
      BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(rayon), boxShadow: ombre);
}

// ---------------------------------------------------------------------------
// Fond à motifs (façon WhatsApp) : 12 petits dessins liés à l'immobilier
// ---------------------------------------------------------------------------
const _icones = [
  'M3 10.5 12 3.5l9 7M5 9v11h14V9M10 20v-6h4v6',
  'M7 16a4 4 0 1 1 3.8-5.2H21v3h-2v2h-2.5v-2h-5.7A4 4 0 0 1 7 16z',
  'M6 21V4h12v17M3 21h18M14.5 12.5h.01',
  'M3 21h18M5 21V7l7-4 7 4v14M9 9h1M14 9h1M9 13h1M14 13h1M9 17h1M14 17h1',
  'M4 11h16v6H4zM6 17v3M18 17v3M6 11V8a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v3',
  'M9 21h6M10 17h4M12 3a6 6 0 0 0-3.5 10.9c.4.3.5.7.5 1.1v2h6v-2c0-.4.1-.8.5-1.1A6 6 0 0 0 12 3z',
  'M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21zM12 12a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z',
  'M12 21v-5M7 16h10l-5-13zM8.5 11h7',
  'M4 4h16v16H4zM12 4v16M4 12h16',
  'M5 17h14l-1.5-6.5A2 2 0 0 0 15.6 9H8.4a2 2 0 0 0-1.9 1.5zM7 17v2M17 17v2M3 13h2M19 13h2',
  'M3 21h18M6 21v-8l-2 1M18 21v-8l2 1M6 13l6-5 6 5M10 21v-4h4v4',
  'M12 3l2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.4l-5.2 2.7 1-5.8L3.5 9.2l5.9-.9z',
];
final List<Path> _chemins = _icones.map(parseSvgPathData).toList();

class SgMotifs extends StatelessWidget {
  final Color couleur;
  final double decalage; // pour le défilement lent
  const SgMotifs({super.key, required this.couleur, this.decalage = 0});

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ClipRect(child: CustomPaint(painter: _MotifsPainter(couleur, decalage), size: Size.infinite)),
      );
}

class _MotifsPainter extends CustomPainter {
  final Color couleur;
  final double decalage;
  _MotifsPainter(this.couleur, this.decalage);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = couleur
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    const pas = 66.0;
    final lignes = (size.height / pas).ceil() + 2;
    final colonnes = (size.width / pas).ceil() + 1;
    for (var r = 0; r < lignes; r++) {
      for (var c = 0; c < colonnes; c++) {
        final i = (r * 5 + c * 7) % _chemins.length;
        final x = c * pas + (r.isOdd ? 33 : 4);
        final y = r * pas + 8 - (decalage % pas);
        final angle = ((r * 5 + c * 11) % 7 - 3) * 8 * math.pi / 180;
        canvas.save();
        canvas.translate(x + 13, y + 13);
        canvas.rotate(angle);
        canvas.scale(26 / 24);
        canvas.translate(-12, -12);
        canvas.drawPath(_chemins[i], p);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_MotifsPainter o) => o.decalage != decalage || o.couleur != couleur;
}

// ---------------------------------------------------------------------------
// Logo : carré blanc avec la maison
// ---------------------------------------------------------------------------
class SgLogo extends StatelessWidget {
  final double taille;
  const SgLogo({super.key, this.taille = 112});

  @override
  Widget build(BuildContext context) => Container(
        width: taille,
        height: taille,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(taille * 0.3),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 40, offset: const Offset(0, 18))],
        ),
        child: Center(child: CustomPaint(size: Size.square(taille * 0.52), painter: _LogoPainter())),
      );
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    Paint trait(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(parseSvgPathData('m3 10.5 9-7 9 7M5 9v11h14V9'), trait(SG.bleu));
    canvas.drawPath(parseSvgPathData('M10 20v-6h4v6'), trait(SG.bordeaux));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Écran de lancement animé
// ---------------------------------------------------------------------------
class SgSplash extends StatefulWidget {
  const SgSplash({super.key});

  @override
  State<SgSplash> createState() => _SgSplashState();
}

class _SgSplashState extends State<SgSplash> with TickerProviderStateMixin {
  late final AnimationController _boucle =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3200));
  late final AnimationController _ondes =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
  late final AnimationController _barre =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  late final AnimationController _entree =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final AnimationController _fond = AnimationController(vsync: this, duration: const Duration(seconds: 9));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduit = MediaQuery.of(context).disableAnimations;
    if (reduit) {
      _boucle.value = 0.8;
      _entree.value = 1;
      _ondes.stop();
      _barre.stop();
      _fond.stop();
    } else if (!_entree.isAnimating && _entree.value == 0) {
      _boucle.repeat();
      _ondes.repeat();
      _barre.repeat();
      _fond.repeat();
      _entree.forward();
    }
  }

  @override
  void dispose() {
    _boucle.dispose();
    _ondes.dispose();
    _barre.dispose();
    _entree.dispose();
    _fond.dispose();
    super.dispose();
  }

  Widget _onde(double decalage) => AnimatedBuilder(
        animation: _ondes,
        builder: (_, __) {
          final t = (_ondes.value + decalage) % 1.0;
          return Transform.scale(
            scale: 1 + 0.9 * t,
            child: Opacity(
              opacity: _ondes.isAnimating ? 0.5 * (1 - t) : 0,
              child: Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SG.bleu,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _fond,
              builder: (_, __) => SgMotifs(couleur: Colors.white.withValues(alpha: 0.13), decalage: _fond.value * 66),
            ),
          ),
          Positioned(
            left: -150,
            bottom: -200,
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(shape: BoxShape.circle, color: SG.bordeaux.withValues(alpha: 0.85)),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 112,
                  height: 112,
                  child: Stack(alignment: Alignment.center, children: [
                    _onde(0),
                    _onde(0.5),
                    ScaleTransition(
                      scale: CurvedAnimation(parent: _entree, curve: const Interval(0, 0.75, curve: Curves.elasticOut)),
                      child: const SgLogo(),
                    ),
                  ]),
                ),
                const SizedBox(height: 30),
                FadeTransition(
                  opacity: CurvedAnimation(parent: _entree, curve: const Interval(0.35, 1)),
                  child: const Column(children: [
                    Text('SG Consulting Immo',
                        style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                    SizedBox(height: 6),
                    Text('Votre logement, simplement', style: TextStyle(color: Color(0xFFc9d8f0), fontSize: 14)),
                  ]),
                ),
              ],
            ),
          ),
          // Petite maison 3D au-dessus de la barre de chargement
          Positioned(
            bottom: 104,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedBuilder(
                animation: _boucle,
                builder: (_, __) {
                  final flotte = math.sin(_boucle.value * 2 * math.pi) * 4;
                  return Transform.translate(
                    offset: Offset(0, -flotte.abs()),
                    child: CustomPaint(size: const Size(104, 94), painter: _Maison3D(_boucle.value)),
                  );
                },
              ),
            ),
          ),
          Positioned(
            bottom: 90,
            left: 0,
            right: 0,
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  width: 120,
                  height: 5,
                  color: Colors.white24,
                  child: AnimatedBuilder(
                    animation: _barre,
                    builder: (_, __) => FractionalTranslation(
                      translation: Offset(-1 + 3.6 * _barre.value, 0),
                      child: FractionallySizedBox(
                        widthFactor: 0.4,
                        alignment: Alignment.centerLeft,
                        child: Container(
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            bottom: 52,
            left: 0,
            right: 0,
            child: Text('Chargement…', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFc9d8f0), fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

/// Maison en relief : la porte s'ouvre, la lumière s'allume, un personnage apparaît
class _Maison3D extends CustomPainter {
  final double t; // 0 → 1 en boucle
  _Maison3D(this.t);

  double _etape(double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

  Path _poly(List<double> pts) {
    final p = Path()..moveTo(pts[0], pts[1]);
    for (var i = 2; i < pts.length; i += 2) {
      p.lineTo(pts[i], pts[i + 1]);
    }
    return p..close();
  }

  Paint _degrade(Rect r, Color a, Color b) =>
      Paint()..shader = LinearGradient(colors: [a, b], begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(r);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 120, size.height / 110);
    canvas.translate(0, 6);
    final zone = const Rect.fromLTWH(0, 0, 120, 100);

    canvas.drawOval(Rect.fromCenter(center: const Offset(60, 88), width: 100, height: 20),
        Paint()..color = Colors.black.withValues(alpha: 0.22));
    canvas.drawPath(_poly([20, 60, 60, 80, 60, 50, 20, 30]), _degrade(zone, Colors.white, const Color(0xFFdfe7f4)));
    canvas.drawPath(_poly([60, 80, 100, 60, 100, 30, 60, 50]), _degrade(zone, const Color(0xFFb9c8e2), const Color(0xFF93a7cc)));
    canvas.drawPath(_poly([60, 50, 100, 30, 80, 24]), Paint()..color = const Color(0xFFa1b3d6));
    canvas.drawPath(_poly([16, 31, 60, 53, 84, 22, 40, 0]), _degrade(zone, const Color(0xFFb3263b), const Color(0xFF7a1626)));
    canvas.drawPath(_poly([60, 53, 104, 31, 84, 22]), Paint()..color = const Color(0xFF5e101c));
    final fenetre = Paint()..color = const Color(0xFFffd58f);
    canvas.drawPath(_poly([24, 44, 31, 47.5, 31, 40.5, 24, 37]), fenetre);
    canvas.drawPath(_poly([70, 68, 78, 64, 78, 56, 70, 60]), fenetre..color = const Color(0xD9ffd58f));
    canvas.drawPath(_poly([86, 60, 94, 56, 94, 48, 86, 52]), fenetre);

    // Lumière de l'entrée
    final porte = _poly([38, 69, 46, 73, 46, 57, 38, 53]);
    final ouverture = _etape(0.3, 0.6);
    canvas.drawPath(porte, Paint()..color = const Color(0xFFffd58f).withValues(alpha: ouverture));

    // Personnage sur le seuil
    final apparition = _etape(0.5, 0.75);
    if (apparition > 0) {
      canvas.save();
      canvas.translate(0, 3 * (1 - apparition));
      final corps = Path()
        ..moveTo(40.2, 70)
        ..lineTo(41, 61.5)
        ..cubicTo(41.3, 59.5, 44.6, 60.5, 44.4, 62.5)
        ..lineTo(44, 72)
        ..close();
      canvas.drawPath(corps, Paint()..color = const Color(0xFF2f6fd0).withValues(alpha: apparition));
      canvas.drawCircle(const Offset(42.4, 59), 2.4,
          Paint()..shader = const RadialGradient(colors: [Color(0xFFf3c79b), Color(0xFFa8683a)], center: Alignment(-0.3, -0.3))
              .createShader(Rect.fromCircle(center: const Offset(42.4, 59), radius: 2.4)));
      canvas.restore();
    }

    // Porte qui pivote sur sa charnière
    canvas.save();
    canvas.translate(38, 61);
    canvas.scale(1 - 0.88 * ouverture, 1);
    canvas.translate(-38, -61);
    canvas.drawPath(porte, Paint()..color = SG.bleu);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Maison3D o) => o.t != t;
}

// ---------------------------------------------------------------------------
// Barre de navigation flottante
// ---------------------------------------------------------------------------
class SgNavItem {
  final IconData icone;
  final String libelle;
  final int badge;
  const SgNavItem(this.icone, this.libelle, {this.badge = 0});
}

class SgNavFlottante extends StatelessWidget {
  final List<SgNavItem> items;
  final int index;
  final ValueChanged<int> onTap;
  final Color accent;
  const SgNavFlottante({super.key, required this.items, required this.index, required this.onTap, this.accent = SG.bleu});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(22, 0, 22, 14),
        height: 66,
        decoration: BoxDecoration(
          color: SG.nuit,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: SG.nuit.withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (var i = 0; i < items.length; i++)
              Semantics(
                button: true,
                label: items[i].libelle,
                selected: i == index,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: i == index ? accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Badge(
                      isLabelVisible: items[i].badge > 0,
                      label: Text('${items[i].badge}'),
                      backgroundColor: SG.bordeaux,
                      child: Icon(items[i].icone, color: i == index ? Colors.white : const Color(0xFF9aa9c2), size: 23),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Raccourci rond (icône dans une tuile blanche + libellé)
// ---------------------------------------------------------------------------
class SgRaccourci extends StatelessWidget {
  final IconData icone;
  final String libelle;
  final Color couleur;
  final VoidCallback onTap;
  const SgRaccourci({super.key, required this.icone, required this.libelle, required this.couleur, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 56,
            height: 56,
            decoration: SG.carte(rayon: 18),
            child: Icon(icone, color: couleur, size: 25),
          ),
          const SizedBox(height: 8),
          Text(libelle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: SG.texte)),
        ]),
      );
}

/// Ligne d'activité (icône colorée, titre, sous-titre, élément à droite)
class SgLigne extends StatelessWidget {
  final IconData icone;
  final Color couleur;
  final Color fondIcone;
  final String titre;
  final String sousTitre;
  final Widget? fin;
  final VoidCallback? onTap;
  final bool separateur;
  const SgLigne({
    super.key,
    required this.icone,
    required this.couleur,
    required this.fondIcone,
    required this.titre,
    required this.sousTitre,
    this.fin,
    this.onTap,
    this.separateur = true,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(border: separateur ? const Border(bottom: BorderSide(color: SG.trait)) : null),
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: fondIcone, borderRadius: BorderRadius.circular(12)),
              child: Icon(icone, color: couleur, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(titre, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: SG.texte)),
                const SizedBox(height: 2),
                Text(sousTitre, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: SG.gris)),
              ]),
            ),
            if (fin != null) fin!,
          ]),
        ),
      );
}
