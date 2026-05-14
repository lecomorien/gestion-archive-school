import 'package:gestion_archive/data/remote_data_source/firebase_remote_data_source.dart';
import 'package:gestion_archive/domain/entities/document_entity.dart';
import 'package:gestion_archive/domain/repositories/document_repository.dart';

class DocumentRepositoryImpl implements DocumentRepository {
  final FirebaseRemoteDataSource firebaseRemoteDataSource;

  DocumentRepositoryImpl({required this.firebaseRemoteDataSource});

  @override
  Future<void> createDocument(DocumentEntity document) async =>
      firebaseRemoteDataSource.createDocument(document);

  @override
  Future<void> deleteDocument(String idDoc) async =>
      firebaseRemoteDataSource.deleteDocument(idDoc);

  @override
  Future<List<DocumentEntity>> getDocumentsByDate(String date) async =>
      firebaseRemoteDataSource.getDocumentsByDate(date);

  @override
  Future<List<DocumentEntity>> getDocumentsByEtiquette(
    String etiquetteId,
  ) async => firebaseRemoteDataSource.getDocumentsByEtiquette(etiquetteId);

  @override
  Future<List<DocumentEntity>> getDocumentsByEtudiant(
    String etudiantId,
  ) async => firebaseRemoteDataSource.getDocumentsByEtudiant(etudiantId);

  @override
  Future<List<DocumentEntity>> getDocumentsByUser(String userId) async =>
      firebaseRemoteDataSource.getDocumentsByUser(userId);

  @override
  Future<void> updateDocument(DocumentEntity document) async =>
      firebaseRemoteDataSource.updateDocument(document);
}
