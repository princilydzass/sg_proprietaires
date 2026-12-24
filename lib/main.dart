import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'ui/sg_ui.dart';
import 'screens/login_screen.dart';
import 'screens/accueil_screen.dart';
import 'services/session_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SGProprietairesApp());
}

class SGProprietairesApp extends StatelessWidget {
  const SGProprietairesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SG Propriétaires',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: bleuSG, primary: bleuSG),
        scaffoldBackgroundColor: SG.fond,
        appBarTheme: const AppBarTheme(backgroundColor: bleuSG, foregroundColor: Colors.white),
        useMaterial3: true,
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
      ),
      home: const AuthGate(),
    );
  }
}

/// Reprend la session si « Rester connecté » était coché
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    _demarrer();
  }

  Future<void> _demarrer() async {
    final attente = Future.delayed(const Duration(milliseconds: 2600));
    Widget ecran = const LoginScreen();
    try {
      final s = await SessionService.lire();
      if (s != null) {
        final user = FirebaseAuth.instance.currentUser;
        final doc = await FirebaseFirestore.instance.collection('proprietaires').doc(s.docId).get();
        final d = doc.data();
        if ((user == null || user.uid == s.docId) && doc.exists && d != null && (d['statut'] ?? 'actif') == 'actif') {
          final p = Proprietaire(
            docId: doc.id,
            code: (d['codeProprietaire'] ?? s.code).toString(),
            nom: (d['nom'] ?? s.nom).toString(),
            telephone: (d['telephone'] ?? s.telephone).toString(),
          );
          await NotificationService.initialize(p.docId);
          ecran = AccueilScreen(proprietaire: p);
        } else {
          await SessionService.effacer();
        }
      }
    } catch (_) {}
    await attente;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, __, ___) => ecran,
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => const SgSplash();
}
