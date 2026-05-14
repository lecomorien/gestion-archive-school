import 'package:gestion_archive/domain/entities/document_entity.dart';
import 'package:gestion_archive/domain/repositories/document_repository.dart';

class GetDocumentsByEtiquetteIdUsecase {
  final DocumentRepository documentRepository;

  GetDocumentsByEtiquetteIdUsecase({required this.documentRepository});

  Future<List<DocumentEntity>> call(String idEtiquette) {
    return documentRepository.getDocumentsByEtiquette(idEtiquette);
  }
}