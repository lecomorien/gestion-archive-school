import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/domain/entities/document_entity.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/create_document_usecase.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/delete_document_usecase.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/get_documents_by_date_usecase.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/get_documents_by_etiquette_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/get_documents_by_etudiant_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/get_documents_by_user_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/update_document_usecase.dart';
part 'document_state.dart';

class DocumentCubit extends Cubit<DocumentState> {
  final CreateDocumentUsecase createDocumentUsecase;
  final UpdateDocumentUsecase updateDocumentUsecase;
  final DeleteDocumentUsecase deleteDocumentUsecase;
  final GetDocumentsByEtudiantIdUsecase getDocumentsByEtudiantIdUsecase;
  final GetDocumentsByUserIdUsecase getDocumentsByUserIdUsecase;
  final GetDocumentsByEtiquetteIdUsecase getDocumentsByEtiquetteIdUsecase;
  final GetDocumentsByDateUsecase getDocumentsByDateUsecase;

  DocumentCubit({
    required this.createDocumentUsecase,
    required this.updateDocumentUsecase,
    required this.deleteDocumentUsecase,
    required this.getDocumentsByEtudiantIdUsecase,
    required this.getDocumentsByUserIdUsecase,
    required this.getDocumentsByEtiquetteIdUsecase,
    required this.getDocumentsByDateUsecase,
  }) : super(DocumentInitial());

  Future<void> createDocumentSubmit({required DocumentEntity document}) async {
    emit(DocumentLoading());
    try {
      await createDocumentUsecase.call(document);
      await getDocumentsByUser(document.userId!);
      emit(DocumentSuccess('Document créé avec succès'));
    } catch (e) {
      emit(DocumentFailure(error: e.toString()));
    }
  }

  Future<void> getDocumentsByEtudiant(String etudiantId) async {
    emit(DocumentLoading());
    try {
      final documents = await getDocumentsByEtudiantIdUsecase.call(etudiantId);
      emit(DocumentLoaded(documents));
    } catch (e) {
      emit(DocumentFailure(error: e.toString()));
    }
  }
  Future<void> getDocumentsByUser(String userId) async {
    emit(DocumentLoading());
    try {
      final documents = await getDocumentsByUserIdUsecase.call(userId);
      emit(DocumentLoaded(documents));
    } catch (e) {
      emit(DocumentFailure(error: e.toString()));
    }
  }
  Future<void> getDocumentsByEtiquette(String etiquetteId) async {
    emit(DocumentLoading());
    try {
      final documents = await getDocumentsByEtiquetteIdUsecase.call(etiquetteId);
      emit(DocumentLoaded(documents));
    } catch (e) {
      emit(DocumentFailure(error: e.toString()));
    }
  }
  Future<void> getDocumentsByDate(String date) async {
    emit(DocumentLoading());
    try {
      final documents = await getDocumentsByDateUsecase.call(date);
      emit(DocumentLoaded(documents));
    } catch (e) {
      emit(DocumentFailure(error: e.toString()));
    }
  }

  Future<void> updateDocument(DocumentEntity document) async {
    emit(DocumentLoading());
    try {
      await updateDocumentUsecase.call(document);
      await getDocumentsByUser(document.userId!);
      emit(DocumentUpdated(document));
    } catch (e) {
      emit(DocumentFailure(error: e.toString()));
    }
  }

  Future<void> deleteDocument(String idDoc, String userId) async {
    emit(DocumentLoading());
    try {
      await deleteDocumentUsecase.call(idDoc);
      
      await getDocumentsByUser(userId);
      emit(DocumentDeleted(idDoc));
    } catch (e) {
      emit(DocumentFailure(error: e.toString()));
    }
  }
}
