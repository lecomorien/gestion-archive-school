import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/domain/entities/role.dart';
import 'package:gestion_archive/domain/usecases/get_roles_usecase.dart';

part 'role_state.dart';

class RoleCubit extends Cubit<RoleState> {
  final GetRolesUsecase getRolesUsecase;

  RoleCubit({required this.getRolesUsecase}) : super(RoleInitial());

  Future<void> fetchRoles() async {
    try {
      final roles = await getRolesUsecase.call();
      emit(RoleLoaded(roles: roles));
    } catch (e) {
      emit(RoleError(message: e.toString()));
    }
  }
}
