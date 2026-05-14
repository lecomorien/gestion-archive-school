import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:gestion_archive/data/remote_data_source/firebase_remote_data_source.dart';
import 'package:gestion_archive/data/remote_data_source/firebase_remote_data_source_impl.dart';
import 'package:gestion_archive/data/repositories/document_repository_impl.dart';
import 'package:gestion_archive/data/repositories/etiquette_repository_impl.dart';
import 'package:gestion_archive/data/repositories/firebase_repository_impl.dart';
import 'package:gestion_archive/data/repositories/offre_repository_impl.dart';
import 'package:gestion_archive/data/repositories/subscription_repository_impl.dart';
import 'package:gestion_archive/data/repositories/type_abonnement_repository_impl.dart';
import 'package:gestion_archive/domain/repositories/document_repository.dart';
import 'package:gestion_archive/domain/repositories/etiquette_repository.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';
import 'package:gestion_archive/domain/repositories/offre_repository.dart';
import 'package:gestion_archive/domain/repositories/subscription_repository.dart';
import 'package:gestion_archive/domain/repositories/type_abonnement_repository.dart';
import 'package:gestion_archive/domain/usecases/abonnement/cancel_subscription_use_case.dart';
import 'package:gestion_archive/domain/usecases/auth/check_email_unique_usecase.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/create_document_usecase.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/delete_document_usecase.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/get_documents_by_date_usecase.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/get_documents_by_etiquette_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/get_documents_by_etudiant_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/get_documents_by_user_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/document_scolaire/update_document_usecase.dart';
import 'package:gestion_archive/domain/usecases/etiquette/create_etiquette_usecase.dart';
import 'package:gestion_archive/domain/usecases/etiquette/delete_etiquette_usecase.dart';
import 'package:gestion_archive/domain/usecases/etiquette/get_etiquette_by_date_usecase.dart';
import 'package:gestion_archive/domain/usecases/etiquette/get_etiquette_by_etudiantId_usecase.dart';
import 'package:gestion_archive/domain/usecases/etiquette/get_etiquette_by_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/etiquette/get_etiquette_by_userId_usecase.dart';
import 'package:gestion_archive/domain/usecases/etiquette/update_etiquette_usecase.dart';
import 'package:gestion_archive/domain/usecases/etudiant/delete_etudiant_usecase.dart';
import 'package:gestion_archive/domain/usecases/etudiant/get_etudiant_by_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/etudiant/get_etudiants_by_user_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/etudiant/update_etudiant_usecase.dart';
import 'package:gestion_archive/domain/usecases/get_offres_usecase.dart';
import 'package:gestion_archive/domain/usecases/get_type_abonnements_usecase.dart';
import 'package:gestion_archive/domain/usecases/user/complete_profile_usecase.dart';
import 'package:gestion_archive/domain/usecases/etudiant/create_etudiant_usecase.dart';
import 'package:gestion_archive/domain/usecases/auth/forgot_password_usecase.dart';
import 'package:gestion_archive/domain/usecases/auth/generate_verification_code_usecase.dart';
import 'package:gestion_archive/domain/usecases/user/delete_user_usecase.dart';
import 'package:gestion_archive/domain/usecases/user/get_create_current_user_usecase.dart';
import 'package:gestion_archive/domain/usecases/user/get_current_user_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/get_roles_usecase.dart';
import 'package:gestion_archive/domain/usecases/user/get_update_user_usecase.dart';
import 'package:gestion_archive/domain/usecases/user/get_user_by_id_usecase.dart';
import 'package:gestion_archive/domain/usecases/auth/google_sign_in_usecase.dart';
import 'package:gestion_archive/domain/usecases/user/is_signin_usecase.dart';
import 'package:gestion_archive/domain/usecases/auth/signin_usecase.dart';
import 'package:gestion_archive/domain/usecases/auth/signout_usecase.dart';
import 'package:gestion_archive/domain/usecases/auth/signup_usecase.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/credential/credential_cubit.dart';
import 'package:gestion_archive/presentation/cubit/document_scolaire/document_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etiquette/etiquette_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
import 'package:gestion_archive/presentation/cubit/offre/offre_cubit.dart';
import 'package:gestion_archive/presentation/cubit/role/role_cubit.dart';
import 'package:gestion_archive/presentation/cubit/type_abonnement/type_abonnement_cubit.dart';
import 'package:gestion_archive/presentation/cubit/user/user_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

final sl = GetIt.instance;
bool _isInitialized = false;

Future<void> init() async {
  if (_isInitialized) {
    return;
  }
  //Dio
  sl.registerLazySingleton(() => Dio());
  // bloc
  sl.registerFactory(
    () => AuthCubit(
      isSigninUsecase: sl.call(),
      getCurrentUserIdUsecase: sl.call(),
      signOutUseCase: sl.call(),
      firebaseRepository: sl.call(),
    ),
  );

  sl.registerFactory(
    () => CredentialCubit(
      signupUseCase: sl.call(),
      signinUsecase: sl.call(),
      forgotPasswordUseCase: sl.call(),
      getCreateCurrentUserUseCase: sl.call(),
      googleSignInUseCase: sl.call(),
      signOutUseCase: sl.call(),
      generateVerificationCodeUsecase: sl.call(),
      getUserByIdUsecase: sl.call(),
      cancelSubscriptionUseCase: sl.call(),
      firebaseStorage: sl.call(),
      firebaseAuth: sl.call(),
      etudiantCubit: sl.call(),
      firebaseFirestore: sl.call(),
      checkEmailUniqueUseCase: sl.call(),
    ),
  );
  sl.registerFactory(
    () => UserCubit(
      getUserByIdUsecase: sl.call(),
      getUpdateUserUseCase: sl.call(),
      deleteUserUsecase: sl.call(),
      remoteDataSource: sl.call(),
    ),
  );
  sl.registerFactory(() => RoleCubit(getRolesUsecase: sl.call()));
  sl.registerFactory(() => OffreCubit(getOffresUsecase: sl.call()));
  sl.registerFactory(
    () => TypeAbonnementCubit(getTypeAbonnementsUsecase: sl.call()),
  );
  sl.registerFactory(
    () => EtudiantCubit(
      createEtudiantUsecase: sl.call(),
      getEtudiantsByUserIdUsecase: sl.call(),
      deleteEtudiantUsecase: sl.call(),
      updateEtudiantUsecase: sl.call(),
      getEtudiantByIdUsecase: sl.call(),

      firebaseAuth: sl.call(),
      getDocumentsByEtudiantIdUsecase: sl.call()
    ),
  );

  sl.registerFactory(
    () => EtiquetteCubit(
      createEtiquetteUsecase: sl.call(),
      getEtiquettesByUserIdUsecase: sl.call(),
      deleteEtiquetteUsecase: sl.call(),
      updateEtiquetteUsecase: sl.call(),
      getEtiquettesByDateUsecase: sl.call(),
      getEtiquetteByIdUsecase: sl.call(),
      getEtiquetteByEtudiantidUsecase: sl.call(),
    ),
  );

  sl.registerFactory(
    () => DocumentCubit(
      createDocumentUsecase: sl.call(),
      getDocumentsByEtudiantIdUsecase: sl.call(),
      updateDocumentUsecase: sl.call(),
      deleteDocumentUsecase: sl.call(),
      getDocumentsByUserIdUsecase: sl.call(),
      getDocumentsByEtiquetteIdUsecase: sl.call(),
      getDocumentsByDateUsecase: sl.call(),
    ),
  );

  //user cases
  // authcubit usecases
  sl.registerLazySingleton<GetCreateCurrentUserUseCase>(
    () => GetCreateCurrentUserUseCase(repository: sl.call()),
  );
  sl.registerLazySingleton<ForgotPasswordUseCase>(
    () => ForgotPasswordUseCase(repository: sl.call()),
  );
  sl.registerLazySingleton<SignOutUseCase>(
    () => SignOutUseCase(repository: sl.call()),
  );
  sl.registerLazySingleton<GetCurrentUserIdUsecase>(
    () => GetCurrentUserIdUsecase(firebaseRepository: sl.call()),
  );
  sl.registerLazySingleton<IsSigninUsecase>(
    () => IsSigninUsecase(firebaseRepository: sl.call()),
  );
  sl.registerLazySingleton<SigninUsecase>(
    () => SigninUsecase(firebaseRepository: sl.call()),
  );
  sl.registerLazySingleton<SignupUseCase>(
    () => SignupUseCase(firebaseRepository: sl.call()),
  );
  sl.registerLazySingleton<GenerateVerificationCodeUsecase>(
    () => GenerateVerificationCodeUsecase(firebaseRepository: sl.call()),
  );
  sl.registerLazySingleton<CheckEmailUniqueUseCase>(
    () => CheckEmailUniqueUseCase(repository: sl.call()),
  );

  sl.registerLazySingleton<GoogleSignInUseCase>(
    () => GoogleSignInUseCase(repository: sl.call()),
  );

  sl.registerLazySingleton<CompleteProfileUsecase>(
    () => CompleteProfileUsecase(repository: sl.call()),
  );

  sl.registerLazySingleton<GetUpdateUserUseCase>(
    () => GetUpdateUserUseCase(repository: sl.call()),
  );

  sl.registerLazySingleton<DeleteUserUsecase>(
    () => DeleteUserUsecase(firebaseRepository: sl.call()),
  );

  sl.registerLazySingleton<CreateEtudiantUsecase>(
    () => CreateEtudiantUsecase(firebaseRepository: sl.call()),
  );
  sl.registerLazySingleton<GetUserByIdUsecase>(
    () => GetUserByIdUsecase(firebaseRepository: sl.call()),
  );
  sl.registerLazySingleton<GetEtudiantsByUserIdUsecase>(
    () => GetEtudiantsByUserIdUsecase(firebaseRepository: sl.call()),
  );
  sl.registerLazySingleton<DeleteEtudiantUsecase>(
    () => DeleteEtudiantUsecase(firebaseRepository: sl.call()),
  );
  sl.registerLazySingleton<UpdateEtudiantUsecase>(
    () => UpdateEtudiantUsecase(firebaseRepository: sl.call()),
  );
  sl.registerLazySingleton<GetEtudiantByIdUsecase>(
    () => GetEtudiantByIdUsecase(firebaseRepository: sl.call()),
  );

  // abonnement

  sl.registerLazySingleton<GetOffresUsecase>(
    () => GetOffresUsecase(firebaseRepository: sl.call()),
  );

  sl.registerLazySingleton<GetTypeAbonnementsUsecase>(
    () => GetTypeAbonnementsUsecase(firebaseRepository: sl.call()),
  );
  sl.registerLazySingleton<CancelSubscriptionUseCase>(
    () => CancelSubscriptionUseCase(subscriptionRepository: sl.call()),
  );

  // les etiquettes
  sl.registerLazySingleton<CreateEtiquetteUsecase>(
    () => CreateEtiquetteUsecase(etiquetteRepository: sl.call()),
  );
  sl.registerLazySingleton<GetEtiquettesByUserIdUsecase>(
    () => GetEtiquettesByUserIdUsecase(etiquetteRepository: sl.call()),
  );
  sl.registerLazySingleton<GetEtiquettesByIdUsecase>(
    () => GetEtiquettesByIdUsecase(etiquetteRepository: sl.call()),
  );
  sl.registerLazySingleton<GetEtiquettesByDateUsecase>(
    () => GetEtiquettesByDateUsecase(etiquetteRepository: sl.call()),
  );
  sl.registerLazySingleton<DeleteEtiquetteUsecase>(
    () => DeleteEtiquetteUsecase(etiquetteRepository: sl.call()),
  );
  sl.registerLazySingleton<UpdateEtiquetteUsecase>(
    () => UpdateEtiquetteUsecase(etiquetteRepository: sl.call()),
  );
  sl.registerLazySingleton<GetEtiquetteByEtudiantidUsecase>(
    () => GetEtiquetteByEtudiantidUsecase(etiquetteRepository: sl.call()),
  );

  // les documents

  sl.registerLazySingleton<CreateDocumentUsecase>(
    () => CreateDocumentUsecase(documentRepository: sl.call()),
  );
  sl.registerLazySingleton<GetDocumentsByEtudiantIdUsecase>(
    () => GetDocumentsByEtudiantIdUsecase(documentRepository: sl.call()),
  );
  sl.registerLazySingleton<UpdateDocumentUsecase>(
    () => UpdateDocumentUsecase(documentRepository: sl.call()),
  );
  sl.registerLazySingleton<DeleteDocumentUsecase>(
    () => DeleteDocumentUsecase(documentRepository: sl.call()),
  );
  sl.registerLazySingleton<GetDocumentsByUserIdUsecase>(
    () => GetDocumentsByUserIdUsecase(documentRepository: sl.call()),
  );
  sl.registerLazySingleton<GetDocumentsByEtiquetteIdUsecase>(
    () => GetDocumentsByEtiquetteIdUsecase(documentRepository: sl.call()),
  );
  sl.registerLazySingleton<GetDocumentsByDateUsecase>(
    () => GetDocumentsByDateUsecase(documentRepository: sl.call()),
  );
  /// fin des uses cases

  // repositoriies

  sl.registerLazySingleton<FirebaseRepository>(
    () => FirebaseRepositoryImpl(firebaseRemoteDataSource: sl.call()),
  );
  sl.registerLazySingleton<OffreRepository>(
    () => OffreRepositoryImpl(firestore: sl()),
  );
  sl.registerLazySingleton<TypeAbonnementRepository>(
    () => TypeAbonnementRepositoryImpl(firestore: sl()),
  );
  sl.registerLazySingleton<SubscriptionRepository>(
    () => SubscriptionRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<EtiquetteRepository>(
    () => EtiquetteRepositoryImpl(firebaseRemoteDataSource: sl()),
  );

  sl.registerLazySingleton<DocumentRepository>(
    () => DocumentRepositoryImpl(firebaseRemoteDataSource: sl.call()),
  );


  //remote data source
  sl.registerLazySingleton<FirebaseRemoteDataSource>(
    () => FirebaseRemoteDataSourceImpl(
      sl.call(),
      sl.call(),
      sl.call(),
      sl.call(),
    ),
  );
  sl.registerLazySingleton<GetRolesUsecase>(
    () => GetRolesUsecase(firebaseRepository: sl.call()),
  );

  //External
  final auth = FirebaseAuth.instance;
  final fireStore = FirebaseFirestore.instance;
  final GoogleSignIn googleSignIn = GoogleSignIn();
  final FirebaseStorage firebaseStorage = FirebaseStorage.instance;
  sl.registerLazySingleton(() => http.Client());

  sl.registerLazySingleton(() => firebaseStorage);

  sl.registerLazySingleton(() => auth);
  sl.registerLazySingleton(() => fireStore);
  sl.registerLazySingleton(() => googleSignIn);

  _isInitialized = true;
}
