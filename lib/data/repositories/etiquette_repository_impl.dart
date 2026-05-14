import 'package:gestion_archive/data/remote_data_source/firebase_remote_data_source.dart';
import 'package:gestion_archive/domain/entities/etiquette_entity.dart';
import 'package:gestion_archive/domain/repositories/etiquette_repository.dart';

class EtiquetteRepositoryImpl extends EtiquetteRepository {
  final FirebaseRemoteDataSource firebaseRemoteDataSource;

  EtiquetteRepositoryImpl({required this.firebaseRemoteDataSource});
  @override
  Future<void> createEtiquette(EtiquetteEntity etiquette) async =>
      firebaseRemoteDataSource.createEtiquette(etiquette);

  @override
  Future<void> deleteEtiquette(String etiquetteId) async =>
      firebaseRemoteDataSource.deleteEtiquette(etiquetteId);

  @override
  Future<List<EtiquetteEntity>> getEtiquettesByDate(String date) async =>
      firebaseRemoteDataSource.getEtiquettesByDate(date);

  @override
  Future<List<EtiquetteEntity>> getEtiquettesByUserId(
    String userId,
  ) async => firebaseRemoteDataSource.getEtiquettesByUserId(userId);

  @override
  Future<List<EtiquetteEntity>> getEtiquettesById(String etiquetteId) async =>
      firebaseRemoteDataSource.getEtiquettesById(etiquetteId);

  @override
  Future<void> updateEtiquette(EtiquetteEntity etiquette) async =>
      firebaseRemoteDataSource.updateEtiquette(etiquette);
      
        @override
        Future<List<EtiquetteEntity>> getEtiquettesByEtudiantId(String etudiantId) async =>
      firebaseRemoteDataSource.getEtiquettesByEtudiantId(etudiantId);
}
