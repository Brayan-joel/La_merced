import "package:cloud_firestore/cloud_firestore.dart";

import "../data/adjudicatarios_data.dart";
import "../models/adjudicatario.dart";

class AdjudicatariosService {
  static final CollectionReference<Map<String, dynamic>> _records =
      FirebaseFirestore.instance.collection("adjudicatarios");

  static Stream<List<Adjudicatario>> watch() {
    return _records
        .orderBy("nombre")
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Adjudicatario.fromMap(doc.data()))
              .toList(),
        );
  }

  static Future<void> seedInitialRecords() async {
    final existing = await _records.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = FirebaseFirestore.instance.batch();
    for (final person in adjudicatarios) {
      batch.set(_records.doc(person.id.toString()), person.toMap());
    }
    await batch.commit();
  }

  static Future<void> save(Adjudicatario person) {
    return _records.doc(person.id.toString()).set(person.toMap());
  }

  static Future<void> delete(Adjudicatario person) {
    return _records.doc(person.id.toString()).delete();
  }
}
