import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/domain/usecases/abonnement/cancel_subscription_use_case.dart';
import 'package:gestion_archive/domain/usecases/auth/check_email_unique_usecase.dart';
import 'package:gestion_archive/domain/usecases/auth/forgot_password_usecase.dart';
import 'package:gestion_archive/domain/usecases/auth/generate_verification_code_usecase.dart';
import 'package:gestion_archive/domain/usecases/user/get_create_current_user_usecase.dart';
import 'package:gestion_archive/domain/usecases/user/get_user_by_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/auth/google_sign_in_usecase.dart';
import 'package:gestion_archive/domain/usecases/auth/signin_usecase.dart';
import 'package:gestion_archive/domain/usecases/auth/signout_usecase.dart';
import 'package:gestion_archive/domain/usecases/auth/signup_usecase.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
part 'credential_state.dart';

class CredentialCubit extends Cubit<CredentialState> {
  final SignupUseCase signupUseCase;
  final SigninUsecase signinUsecase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final GetCreateCurrentUserUseCase getCreateCurrentUserUseCase;
  final GoogleSignInUseCase googleSignInUseCase;
  final SignOutUseCase signOutUseCase;
  final GenerateVerificationCodeUsecase generateVerificationCodeUsecase;
  final CancelSubscriptionUseCase cancelSubscriptionUseCase;
  final FirebaseStorage firebaseStorage;
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firebaseFirestore;

  final GetUserByIdUsecase getUserByIdUsecase;
  final EtudiantCubit etudiantCubit;
  final CheckEmailUniqueUseCase checkEmailUniqueUseCase;

  CredentialCubit({
    required this.signupUseCase,
    required this.signinUsecase,
    required this.forgotPasswordUseCase,
    required this.getCreateCurrentUserUseCase,
    required this.googleSignInUseCase,
    required this.signOutUseCase,
    required this.generateVerificationCodeUsecase,
    required this.getUserByIdUsecase,
    required this.cancelSubscriptionUseCase,
    required this.firebaseStorage,
    required this.firebaseAuth,
    required this.etudiantCubit,
    required this.firebaseFirestore,
    required this.checkEmailUniqueUseCase,
  }) : super(CredentialInitial());

  Future<void> forgotPassword({required UserEntity user}) async {
    try {
      await forgotPasswordUseCase.call(user.email!);
    } on SocketException catch (e) {
      emit(CredentialFailure(error: e.toString()));
    } catch (e) {
      emit(CredentialFailure(error: e.toString()));
    }
  }

  Future<void> requestPasswordReset(String email) async {
    emit(CredentialLoading());
    try {
      final code = await generateVerificationCodeUsecase.call(email);

      await forgotPasswordUseCase.call(email);
      emit(CredentialSuccessCode(code: code));
    } catch (e) {
      emit(CredentialFailure(error: e.toString()));
    }
  }

  Future<void> signInSubmit({required UserEntity user}) async {
    emit(CredentialLoading());
    try {
      await signinUsecase.call(user);

      if (firebaseAuth.currentUser == null) {
        emit(CredentialFailure(error: "Utilisateur non connecté après signIn"));
        return;
      }

      final String uid = firebaseAuth.currentUser!.uid;

      // Vérifier l'attribut isVerified dans Firestore
      final userDoc =
          await firebaseFirestore.collection("users").doc(uid).get();
      if (!userDoc.exists) {
        emit(CredentialFailure(error: "Utilisateur non trouvé"));
        return;
      }

      final userData = userDoc.data()!;
      final bool isVerified = userData['isVerified'] ?? false;

      // Vérifier si l'email est vérifié via Firebase Authentication
      await firebaseAuth.currentUser!.reload();
      final bool emailVerified = firebaseAuth.currentUser!.emailVerified;

      if (emailVerified && !isVerified) {
        await firebaseFirestore.collection("users").doc(uid).update({
          'isVerified': true,
        });
      }

      if (!emailVerified || !isVerified) {
        await firebaseAuth.signOut();
        emit(
          CredentialFailure(
            error: "Veuillez d'abord activer votre compte via l'email envoyé",
          ),
        );
        return;
      }

      await etudiantCubit.getEtudiants(uid);

      bool hasEtudiants = false;
      final etudiantState = etudiantCubit.state;
      if (etudiantState is EtudiantLoaded) {
        hasEtudiants = etudiantState.etudiants.isNotEmpty;
      } else if (etudiantState is EtudiantFailure) {
        emit(CredentialFailure(error: etudiantState.error));
        return;
      }

      emit(CredentialSuccess(uid: uid, hasStudents: hasEtudiants));
    } on SocketException catch (e) {
      emit(CredentialFailure(error: e.toString()));
    } catch (e) {
      emit(CredentialFailure(error: e.toString()));
    }
  }

  Future<void> signInWithGoogle() async {
    emit(CredentialLoading());
    try {
      final uid = await googleSignInUseCase.call();

      /* final String uid = firebaseAuth.currentUser!.uid; */

      await etudiantCubit.getEtudiants(uid);

      bool hasEtudiants = false;
      final etudiantState = etudiantCubit.state;
      if (etudiantState is EtudiantLoaded) {
        hasEtudiants = etudiantState.etudiants.isNotEmpty;
      } else if (etudiantState is EtudiantFailure) {
        emit(CredentialFailure(error: etudiantState.error));
        return;
      }

      emit(CredentialSuccess(uid: uid, hasStudents: hasEtudiants));
    } on SocketException catch (e) {
      emit(CredentialFailure(error: e.toString()));
    } catch (e) {
      emit(CredentialFailure(error: e.toString()));
    }
  }

  Future<void> signUpSubmit({
    required UserEntity user,
    required bool isGoogleSignIn,
  }) async {
    emit(CredentialLoading());
    try {
      final isEmailUnique = await checkEmailUniqueUseCase.call(user.email!);
      if (!isEmailUnique) {
        emit(
          CredentialFailure(
            error: "Cet email est déjà utilisé par un autre utilisateur",
          ),
        );
        return;
      }

      await signupUseCase.signUp(user);

      if (firebaseAuth.currentUser == null) {
        throw Exception("Utilisateur non connecté après création");
      }

      await firebaseAuth.currentUser!.sendEmailVerification();
      await getCreateCurrentUserUseCase.call(user.copyWith(isVerified: false));

      if (!isGoogleSignIn) {
        await signOutUseCase.call();
      }

      emit(CredentialSuccess());
    } on SocketException catch (e) {
      emit(CredentialFailure(error: e.toString()));
    } catch (e) {
      emit(CredentialFailure(error: e.toString()));
    }
  }

  Future<void> newPasswordSubmit({required UserEntity user}) async {}

  UserEntity? _cachedUser;
  Future<UserEntity?> getUserById(String uid) async {
    if (_cachedUser != null && _cachedUser!.id == uid) {
      return _cachedUser;
    }
    try {
      _cachedUser = await getUserByIdUsecase.call(uid);
      return _cachedUser;
    } catch (e) {
      emit(
        CredentialFailure(
          error: 'Erreur lors de la récupération de l\'utilisateur : $e',
        ),
      );
      return null;
    }
  }

  Future<void> cancelSubscription(String uid) async {
    try {
      emit(CredentialLoading());
      await cancelSubscriptionUseCase.call(uid);
      emit(CredentialSuccess());
    } catch (e) {
      emit(
        CredentialFailure(
          error: "Erreur lors de la résiliation de l'abonnement : $e",
        ),
      );
    }
  }
}
