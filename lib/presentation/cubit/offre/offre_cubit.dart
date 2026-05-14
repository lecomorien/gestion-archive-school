import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/domain/entities/offre_entity.dart';
import 'package:gestion_archive/domain/usecases/get_offres_usecase.dart';

part 'offre_state.dart';

class OffreCubit extends Cubit<OffreState> {
  final GetOffresUsecase getOffresUsecase;

  OffreCubit({required this.getOffresUsecase}) : super(OffreInitial());

  Future<void> fetchOffres() async {
    try {
      final offres = await getOffresUsecase.call();
      /* emit(OffreLoaded(offres: offres)); */
      if (!isClosed) { // Vérifie si le Cubit est encore ouvert
        emit(OffreLoaded(offres: offres));
      }
    } catch (e) {
      /* emit(OffreError(message: e.toString())); */
      if (!isClosed) { // Vérifie si le Cubit est encore ouvert
        emit(OffreError(message: e.toString()));
      }
    }
  }
}
