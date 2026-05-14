import 'package:gestion_archive/domain/entities/type_abonnement_entity.dart';

abstract class TypeAbonnementRepository {
  Future<TypeAbonnementEntity> getTypeAbonnement(String typeAbonnementId);
  Future<List<TypeAbonnementEntity>> getAllTypeAbonnements();
}