import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';
import 'package:gestion_archive/domain/usecases/user/get_current_user_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/user/is_signin_usecase.dart';
import 'package:gestion_archive/domain/usecases/auth/signout_usecase.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final IsSigninUsecase isSigninUsecase;
  final GetCurrentUserIdUsecase getCurrentUserIdUsecase;
  final SignOutUseCase signOutUseCase;
  final FirebaseRepository firebaseRepository;

  AuthCubit({
    required this.isSigninUsecase,
    required this.getCurrentUserIdUsecase,
    required this.signOutUseCase,
    required this.firebaseRepository,
  }) : super(AuthInitial());

  Future<void> appStarted() async {
    try {
      bool isSignIn = await isSigninUsecase.call();
      if (isSignIn == true) {
        final uid = await getCurrentUserIdUsecase.call();

        emit(AuthenticatedState(uid: uid));
      } else {
        emit(UnAuthenticated());
      }
    } on SocketException catch (_) {
      emit(UnAuthenticated());
    }
  }

  Future<void> loggedIn() async {
    try {
      final uid = await getCurrentUserIdUsecase.call();
      final userData = await firebaseRepository.getUserData(uid);
      if (userData == null) {
        final user = await firebaseRepository.getCurrentUser();
        final userEntity = UserEntity(
          email: user!.email ?? '',
          firstName: user.displayName?.split(' ').last ?? '',
          lastName: user.displayName?.split(' ').first ?? '',
        );
        await firebaseRepository.getCreateCurrentUser(userEntity);
        emit(ProfileCompletionRequiredState(uid: uid));
      } else {
        bool hasRole = userData.containsKey('roleId') && userData['roleId'] != null;
        bool hasPassword = userData.containsKey('password') && userData['password'] != null && userData['password'] != '';
        if (!hasRole || !hasPassword) {
          emit(ProfileCompletionRequiredState(uid: uid));
        } else {
          emit(AuthenticatedState(uid: uid));
        }
      }
    } catch (e) {
      emit(UnAuthenticated());
    }
  }

  Future<void> loggedOut() async {
    try {
      await signOutUseCase.call();
      emit(UnAuthenticated());
    } catch (_) {
      emit(UnAuthenticated());
    }
  }
}
