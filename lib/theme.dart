import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const bleuSG = Color(0xFF0c428b);
const bordeauxSG = Color(0xFF8b1a2b);
const fondSG = Color(0xFFf1f5f9);

String fcfa(dynamic v) {
  final n = (v is num) ? v.round() : (num.tryParse('$v') ?? 0).round();
  final s = n.abs().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ' ');
  return '${n < 0 ? '-' : ''}$s FCFA';
}

DateTime? enDate(dynamic v) {
  if (v is Timestamp) return v.toDate();
  if (v is DateTime) return v;
  if (v is String) {
    final iso = DateTime.tryParse(v);
    if (iso != null) return iso;
    final m = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})').firstMatch(v);
    if (m != null) return DateTime(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!));
  }
  return null;
}

String dateFr(dynamic v) {
  final d = enDate(v);
  if (d == null) return '';
  String deux(int n) => n.toString().padLeft(2, '0');
  return '${deux(d.day)}/${deux(d.month)}/${d.year}';
}

/// Trie des documents Firestore du plus récent au plus ancien
List<QueryDocumentSnapshot> recents(List<QueryDocumentSnapshot> docs, [List<String> champs = const ['dateCreation']]) {
  int t(QueryDocumentSnapshot d) {
    final m = d.data() as Map<String, dynamic>;
    for (final c in champs) {
      final v = enDate(m[c]);
      if (v != null) return v.millisecondsSinceEpoch;
    }
    return 0;
  }
  return docs.toList()..sort((a, b) => t(b).compareTo(t(a)));
}

Widget videSG(IconData icone, String texte) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icone, size: 56, color: Colors.grey.shade400),
        const SizedBox(height: 12),
        Text(texte, style: TextStyle(color: Colors.grey.shade600), textAlign: TextAlign.center),
      ]),
    );

BoxDecoration carteSG({Color? bord}) => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: bord != null ? Border.all(color: bord, width: 1.2) : null,
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
    );
