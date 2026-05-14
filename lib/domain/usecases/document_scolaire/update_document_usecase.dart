import 'package:gestion_archive/domain/entities/document_entity.dart';
import 'package:gestion_archive/domain/repositories/document_repository.dart';

class UpdateDocumentUsecase {
  final DocumentRepository documentRepository;

  UpdateDocumentUsecase({required this.documentRepository});

  Future<void> call(DocumentEntity document) {
    return documentRepository.updateDocument(document);
  }
}