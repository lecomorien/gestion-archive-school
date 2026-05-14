import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gestion_archive/domain/entities/offre_entity.dart';
import 'package:gestion_archive/domain/repositories/offre_repository.dart';

class OffreRepositoryImpl implements OffreRepository {
  final FirebaseFirestore firestore;

  OffreRepositoryImpl({required this.firestore});

  @override
  Future<List<OffreEntity>> getOffres() async {
    try {
      final snapshot = await firestore.collection('offres').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['idOffre'] = doc.id;
        return OffreEntity.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des offres: $e');
    }
  }
}