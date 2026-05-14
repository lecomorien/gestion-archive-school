import 'package:gestion_archive/domain/entities/document_entity.dart';
import 'package:gestion_archive/domain/repositories/document_repository.dart';

class CreateDocumentUsecase {
  final DocumentRepository documentRepository;

  CreateDocumentUsecase({required this.documentRepository});

  Future<void> call(DocumentEntity document) {
    return documentRepository.createDocument(document);
  }
}
