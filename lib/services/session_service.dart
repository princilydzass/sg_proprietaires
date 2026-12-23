import 'package:shared_preferences/shared_preferences.dart';

/// Propriétaire connecté. docId = id du document Firestore (= uid Firebase Auth),
/// code = codeProprietaire (ex. PR-003/26/NM), utilisé comme proprietaireId partout.
class Proprietaire {
  final String docId, code, nom, telephone;
  const Proprietaire({required this.docId, required this.code, required this.nom, required this.telephone});
}

class SessionService {
  SessionService._();
  static const _cle = 'session_proprietaire';

  static Future<void> enregistrer(Proprietaire p) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_cle, [p.docId, p.code, p.nom, p.telephone]);
  }

  static Future<Proprietaire?> lire() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getStringList(_cle);
    if (v == null || v.length != 4 || v[0].isEmpty) return null;
    return Proprietaire(docId: v[0], code: v[1], nom: v[2], telephone: v[3]);
  }

  static Future<void> effacer() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cle);
  }
}
