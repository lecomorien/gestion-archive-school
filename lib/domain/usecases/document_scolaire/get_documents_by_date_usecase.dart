import 'package:gestion_archive/domain/entities/document_entity.dart';
import 'package:gestion_archive/domain/repositories/document_repository.dart';

class GetDocumentsByDateUsecase {
  final DocumentRepository documentRepository;

  GetDocumentsByDateUsecase({required this.documentRepository});

  Future<List<DocumentEntity>> call(String date) {
    return documentRepository.getDocumentsByDate(date);
  }
}