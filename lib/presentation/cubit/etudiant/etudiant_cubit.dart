import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/get_documents_by_etudiant_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/etudiant/create_etudiant_usecase.dart';
import 'package:gestion_archive/domain/usecases/etudiant/delete_etudiant_usecase.dart';
import 'package:gestion_archive/domain/usecases/etudiant/get_etudiant_by_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/etudiant/get_etudiants_by_user_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/etudiant/update_etudiant_usecase.dart';

part 'etudiant_state.dart';

class EtudiantCubit extends Cubit<EtudiantState> {
  final GetEtudiantsByUserIdUsecase getEtudiantsByUserIdUsecase;
  final CreateEtudiantUsecase createEtudiantUsecase;
  final DeleteEtudiantUsecase deleteEtudiantUsecase;
  final UpdateEtudiantUsecase updateEtudiantUsecase;
  final GetEtudiantByIdUsecase getEtudiantByIdUsecase;
  final FirebaseAuth firebaseAuth;
  String? uid;

  final GetDocumentsByEtudiantIdUsecase getDocumentsByEtudiantIdUsecase;

  EtudiantCubit({
    required this.createEtudiantUsecase,
    required this.getEtudiantsByUserIdUsecase,
    required this.deleteEtudiantUsecase,
    required this.updateEtudiantUsecase,
    required this.getEtudiantByIdUsecase,
    required this.firebaseAuth,
    required this.getDocumentsByEtudiantIdUsecase,
  }) : super(EtudiantInitial()) {
    if (uid != null) {
      getEtudiants(uid!);
    }
  }

  void setUid(String userUid) {
    uid = userUid;
  }

  Future<void> createEtudiantSubmit({required EtudiantEntity etudiant}) async {
    emit(EtudiantLoading());
    try {
      await createEtudiantUsecase.call(etudiant);
      emit(EtudiantSuccess());
    } catch (e) {
      emit(EtudiantFailure(error: e.toString()));
    }
  }

  Future<void> getEtudiants(String userId) async {
    emit(EtudiantLoading());
    try {
      final etudiants = await getEtudiantsByUserIdUsecase.call(userId);
      emit(EtudiantLoaded(etudiants));
    } catch (e) {
      emit(EtudiantFailure(error: e.toString()));
    }
  }

  Future<void> deleteEtudiant(String etudiantId) async {
    emit(EtudiantLoading());
    try {
      await deleteEtudiantUsecase.call(etudiantId);
      emit(EtudiantDeleted(etudiantId));
    } catch (e) {
      emit(EtudiantFailure(error: e.toString()));
    }
  }

  Future<void> updateEtudiant(EtudiantEntity etudiant) async {
    emit(EtudiantLoading());
    try {
      await updateEtudiantUsecase.call(etudiant);
      emit(EtudiantUpdated(etudiant));
    } catch (e) {
      emit(EtudiantFailure(error: e.toString()));
    }
  }

  EtudiantEntity? _cachedEtudiant;
  Future<EtudiantEntity?> getEtudiantById(String etudiantId) async {
    try {
      final etudiant = await getEtudiantByIdUsecase.call(etudiantId);
      _cachedEtudiant = etudiant;
      return _cachedEtudiant;
    } catch (e) {
      emit(
        EtudiantFailure(
          error: "Erreur lors de la récupération de l'enfant : $e",
        ),
      );
      return null;
    }
  }

  Future<String> getCurrentUId() async {
    final user = firebaseAuth.currentUser;
    if (user == null) {
      throw Exception("Aucun utilisateur connecté");
    }
    return user.uid;
  }

  
}
