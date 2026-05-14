import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/domain/entities/etiquette_entity.dart';
import 'package:gestion_archive/domain/usecases/etiquette/create_etiquette_usecase.dart';
import 'package:gestion_archive/domain/usecases/etiquette/delete_etiquette_usecase.dart';
import 'package:gestion_archive/domain/usecases/etiquette/get_etiquette_by_date_usecase.dart';
import 'package:gestion_archive/domain/usecases/etiquette/get_etiquette_by_etudiantId_usecase.dart';
import 'package:gestion_archive/domain/usecases/etiquette/get_etiquette_by_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/etiquette/get_etiquette_by_userId_usecase.dart';
import 'package:gestion_archive/domain/usecases/etiquette/update_etiquette_usecase.dart';

part 'etiquette_state.dart';

class EtiquetteCubit extends Cubit<EtiquetteState> {
  final CreateEtiquetteUsecase createEtiquetteUsecase;
  final GetEtiquettesByUserIdUsecase getEtiquettesByUserIdUsecase;
  final DeleteEtiquetteUsecase deleteEtiquetteUsecase;
  final UpdateEtiquetteUsecase updateEtiquetteUsecase;
  final GetEtiquettesByDateUsecase getEtiquettesByDateUsecase;
  final GetEtiquettesByIdUsecase getEtiquetteByIdUsecase;
  final GetEtiquetteByEtudiantidUsecase getEtiquetteByEtudiantidUsecase;

  EtiquetteCubit({
    required this.createEtiquetteUsecase,
    required this.getEtiquettesByUserIdUsecase,
    required this.deleteEtiquetteUsecase,
    required this.updateEtiquetteUsecase,
    required this.getEtiquettesByDateUsecase,
    required this.getEtiquetteByIdUsecase,
    required this.getEtiquetteByEtudiantidUsecase,
  }) : super(EtiquetteInitial());

  Future<void> createEtiquetteSubmit({
    required EtiquetteEntity etiquette,
  }) async {
    emit(EtiquetteLoading());
    try {
      await createEtiquetteUsecase.call(etiquette);
      await getEtiquettesByUserId(etiquette.userId!);
      emit(EtiquetteSuccess());
    } catch (e) {
      emit(EtiquetteFailure(error: e.toString()));
    }
  }

  Future<void> getEtiquettesByEtudiantId(String etudiantId) async {
    emit(EtiquetteLoading());
    try {
      final etiquettes = await getEtiquetteByEtudiantidUsecase.call(
        etudiantId,
      );
      emit(EtiquetteLoaded(etiquettes));
    } catch (e) {
      emit(EtiquetteFailure(error: e.toString()));
    }
  }

  Future<void> getEtiquettesByUserId(String userId) async {
    emit(EtiquetteLoading());
    try {
      final etiquettes = await getEtiquettesByUserIdUsecase.call(userId);
      emit(EtiquetteLoaded(etiquettes));
    } catch (e) {
      emit(EtiquetteFailure(error: e.toString()));
    }
  }

  Future<void> getEtiquettesById(String etiquetteId) async {
    emit(EtiquetteLoading());
    try {
      final etiquettes = await getEtiquetteByIdUsecase.call(etiquetteId);
      emit(EtiquetteLoaded(etiquettes));
    } catch (e) {
      emit(EtiquetteFailure(error: e.toString()));
    }
  }

  Future<void> getEtiquettesByDate(String userId) async {
    emit(EtiquetteLoading());
    try {
      final etiquettes = await getEtiquettesByDateUsecase.call(userId);
      emit(EtiquetteLoaded(etiquettes));
    } catch (e) {
      emit(EtiquetteFailure(error: e.toString()));
    }
  }

  Future<void> deleteEtiquette(String etiquetteId) async {
    emit(EtiquetteLoading());
    try {
      await deleteEtiquetteUsecase.call(etiquetteId);
      final userId = (state as EtiquetteLoaded).etiquettes.first.userId;
      await getEtiquettesByUserId(userId!);
      emit(EtiquetteDeleted(etiquetteId));
    } catch (e) {
      emit(EtiquetteFailure(error: e.toString()));
    }
  }

  Future<void> updateEtiquette(EtiquetteEntity etiquette) async {
    emit(EtiquetteLoading());
    try {
      await updateEtiquetteUsecase.call(etiquette);
      await getEtiquettesByUserId(etiquette.userId!);
      emit(EtiquetteUpdated(etiquette));
    } catch (e) {
      emit(EtiquetteFailure(error: e.toString()));
    }
  }
}
