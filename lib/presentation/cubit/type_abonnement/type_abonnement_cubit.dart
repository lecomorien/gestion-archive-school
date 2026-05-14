import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/domain/entities/type_abonnement_entity.dart';
import 'package:gestion_archive/domain/usecases/get_type_abonnements_usecase.dart';

part 'type_abonnement_state.dart';

class TypeAbonnementCubit extends Cubit<TypeAbonnementState> {
  final GetTypeAbonnementsUsecase getTypeAbonnementsUsecase;

  TypeAbonnementCubit({required this.getTypeAbonnementsUsecase})
    : super(TypeAbonnementInitial());

  Future<void> fetchTypeAbonnements() async {
    try {
      final types = await getTypeAbonnementsUsecase.call();
      if (!isClosed) {
        emit(TypeAbonnementLoaded(types: types));
      }
    } catch (e) {
      if (!isClosed) {
        emit(TypeAbonnementError(message: e.toString()));
      }
    }
  }
}
