import 'package:gestion_archive/domain/entities/document_entity.dart';

abstract class DocumentRepository {
  Future<void> createDocument(DocumentEntity document);
  Future<void> updateDocument(DocumentEntity document);
  Future<void> deleteDocument(String idDoc);
  Future<List<DocumentEntity>> getDocumentsByEtudiant(String etudiantId);
  Future<List<DocumentEntity>> getDocumentsByUser(String userId);
  Future<List<DocumentEntity>> getDocumentsByEtiquette(String etiquetteId);
  Future<List<DocumentEntity>> getDocumentsByDate(String date);
  
}
