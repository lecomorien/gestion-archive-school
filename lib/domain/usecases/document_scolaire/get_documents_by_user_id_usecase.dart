import 'package:gestion_archive/domain/entities/document_entity.dart';
import 'package:gestion_archive/domain/repositories/document_repository.dart';

class GetDocumentsByUserIdUsecase {
  final DocumentRepository documentRepository;

  GetDocumentsByUserIdUsecase({required this.documentRepository});

  Future<List<DocumentEntity>> call(String idUser) {
    return documentRepository.getDocumentsByUser(idUser);
  }
}