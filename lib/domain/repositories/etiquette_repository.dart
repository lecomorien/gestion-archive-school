import 'package:gestion_archive/domain/entities/etiquette_entity.dart';

abstract class EtiquetteRepository {
  Future<void> createEtiquette(EtiquetteEntity etiquette);
  Future<List<EtiquetteEntity>> getEtiquettesByUserId(String userId);
  Future<List<EtiquetteEntity>> getEtiquettesById(String etiquetteId);
  Future<List<EtiquetteEntity>> getEtiquettesByDate(String date);
  Future<void> deleteEtiquette(String etiquetteId);
  Future<void> updateEtiquette(EtiquetteEntity etiquette);
  Future<List<EtiquetteEntity>> getEtiquettesByEtudiantId(String etudiantId);
}