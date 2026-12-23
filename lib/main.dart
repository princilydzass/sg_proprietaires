import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'theme.dart';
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
        scaffoldBackgroundColor: fondSG,
        appBarTheme: const AppBarTheme(backgroundColor: bleuSG, foregroundColor: Colors.white),
        useMaterial3: true,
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
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ecran));
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: bleuSG,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
}
