import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/data/remote_data_source/firebase_remote_data_source.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/domain/usecases/user/delete_user_usecase.dart';
import 'package:gestion_archive/domain/usecases/user/get_update_user_usecase.dart';
import 'package:gestion_archive/domain/usecases/user/get_user_by_id_usecase.dart';

part 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  final FirebaseRemoteDataSource remoteDataSource;
  final GetUpdateUserUseCase getUpdateUserUseCase;
  final DeleteUserUsecase deleteUserUsecase;

  final GetUserByIdUsecase getUserByIdUsecase;

  UserCubit({
    required this.getUserByIdUsecase,
    required this.getUpdateUserUseCase,
    required this.deleteUserUsecase,
    required this.remoteDataSource,
  }) : super(UserInitial());

  UserEntity? _cachedUser;
  Future<UserEntity?> getUserById(String uid) async {
    try {
      final user = await getUserByIdUsecase.call(uid);
      _cachedUser = user;
      return _cachedUser;
      /* return user; */
    } catch (e) {
      emit(
        UserFailure(
          error: 'Erreur lors de la récupération de l\'utilisateur : $e',
        ),
      );
      return null;
    }
  }

  Future<void> getUpdateUser(UserEntity user) async {
    emit(UserLoading());
    try {
      await getUpdateUserUseCase.call(user);
      _cachedUser = user;
      emit(UserSuccessUpload(user));
    } catch (e) {
      emit(UserFailure(error: e.toString()));
    }
  }

  Future<void> deleteUser(String uid) async {
    try {
      emit(UserLoading());
      await deleteUserUsecase.call(uid);
      _cachedUser = null;
      emit(UserSuccess());
    } catch (e) {
      emit(UserFailure(error: "Erreur lors de la suppression du profil : $e"));
    }
  }
}
