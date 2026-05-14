import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gestion_archive/domain/entities/type_abonnement_entity.dart';
import 'package:gestion_archive/domain/repositories/type_abonnement_repository.dart';

class TypeAbonnementRepositoryImpl implements TypeAbonnementRepository {
  final FirebaseFirestore firestore;

  TypeAbonnementRepositoryImpl({required this.firestore});

  @override
  Future<TypeAbonnementEntity> getTypeAbonnement(String typeAbonnementId) async {
    try {
      final doc = await firestore.collection('typeAbonnement').doc(typeAbonnementId).get();
      if (!doc.exists) {
        throw Exception('TypeAbonnement $typeAbonnementId non trouvé');
      }
      final data = doc.data()!;
      data['typeAbonnementId'] = doc.id;
      return TypeAbonnementEntity.fromJson(data);
    } catch (e) {
      throw Exception('Erreur lors de la récupération du typeAbonnement: $e');
    }
  }
  @override
  Future<List<TypeAbonnementEntity>> getAllTypeAbonnements() async {
    try {
      final snapshot = await firestore.collection('typeAbonnement').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['typeAbonnementId'] = doc.id;
        return TypeAbonnementEntity.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des types d\'abonnement: $e');
    }
  }
}