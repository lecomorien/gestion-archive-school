import 'package:gestion_archive/domain/entities/document_entity.dart';
import 'package:gestion_archive/domain/repositories/document_repository.dart';

class GetDocumentsByEtudiantIdUsecase {
  final DocumentRepository documentRepository;

  GetDocumentsByEtudiantIdUsecase({required this.documentRepository});

  Future<List<DocumentEntity>> call(String idEtudiant) {
    return documentRepository.getDocumentsByEtudiant(idEtudiant);
  }
}