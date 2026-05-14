import 'package:gestion_archive/domain/repositories/document_repository.dart';

class DeleteDocumentUsecase {
   final DocumentRepository documentRepository;

  DeleteDocumentUsecase({required this.documentRepository});

  Future<void> call(String idDocument) {
    return documentRepository.deleteDocument(idDocument);
  }
}