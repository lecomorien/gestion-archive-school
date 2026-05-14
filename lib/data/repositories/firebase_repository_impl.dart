import 'package:firebase_auth/firebase_auth.dart';
import 'package:gestion_archive/data/remote_data_source/firebase_remote_data_source.dart';
import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/domain/entities/offre_entity.dart';
import 'package:gestion_archive/domain/entities/role.dart';
import 'package:gestion_archive/domain/entities/type_abonnement_entity.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class FirebaseRepositoryImpl implements FirebaseRepository {
  final FirebaseRemoteDataSource firebaseRemoteDataSource;

  FirebaseRepositoryImpl({required this.firebaseRemoteDataSource});
  @override
  Future<void> forgotPassword(String email) async =>
      firebaseRemoteDataSource.forgotPassword(email);

  @override
  Future<void> getCreateCurrentUser(UserEntity user) async =>
      firebaseRemoteDataSource.getCreateCurrentUser(user);

  @override
  Future<String> getCurrentUId() async =>
      firebaseRemoteDataSource.getCurrentUId();
  @override
  Future<bool> isEmailUnique(String email) async =>
      firebaseRemoteDataSource.isEmailUnique(email);

  @override
  Future<void> getUpdateUser(UserEntity user) async =>
      firebaseRemoteDataSource.getUpdateUser(user);

  @override
  Future<String> googleAuth() async => firebaseRemoteDataSource.googleAuth();

  @override
  Future<bool> isSignIn() async => firebaseRemoteDataSource.isSignIn();

  @override
  Future<void> signIn(UserEntity user) async =>
      firebaseRemoteDataSource.signIn(user);

  @override
  Future<void> signOut() async => firebaseRemoteDataSource.signOut();

  @override
  Future<void> signUp(UserEntity user) async =>
      firebaseRemoteDataSource.signUp(user);

  @override
  Future<List<Role>> getRoles() async {
    final roleModel = await firebaseRemoteDataSource.getRoles();
    return roleModel.map((model) => model.toEntity()).toList();
  }

  @override
  Future<String> generateVerificationCode(String email) async =>
      firebaseRemoteDataSource.generateVerificationCode(email);

  @override
  Future<void> completeProfile(UserEntity user) async =>
      firebaseRemoteDataSource.completeProfile(user);

  @override
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    return await firebaseRemoteDataSource.getUserData(uid);
  }

  @override
  Future<User?> getCurrentUser() async {
    return firebaseRemoteDataSource.getCurrentUser();
  }

  @override
  Future<void> createEtudiant(EtudiantEntity etudiant) async =>
      firebaseRemoteDataSource.createEtudiant(etudiant);

  @override
  Future<UserEntity?> getUserById(String uid) async =>
      firebaseRemoteDataSource.getUserById(uid);

  @override
  Future<List<EtudiantEntity>> getEtudiantsByUserId(String userId) async =>
      firebaseRemoteDataSource.getEtudiantsByUserId(userId);

  @override
  Future<void> deleteEtudiant(String etudiantId) async =>
      firebaseRemoteDataSource.deleteEtudiant(etudiantId);

  @override
  Future<void> updateEtudiant(EtudiantEntity etudiant) async =>
      firebaseRemoteDataSource.updateEtudiant(etudiant);

  @override
  Future<void> deleteUser(String uid) async =>
      firebaseRemoteDataSource.deleteUser(uid);

  @override
  Future<EtudiantEntity?> getEtudiantById(String etudiantId) async =>
      firebaseRemoteDataSource.getEtudiantById(etudiantId);

  @override
  Future<List<TypeAbonnementEntity>> getAllTypeAbonnements() async{
    final type = await firebaseRemoteDataSource.getAllTypeAbonnements();
    return type.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<OffreEntity>> getOffres() async {
    final offres = await firebaseRemoteDataSource.getOffres();
    return offres.map((model) => model.toEntity()).toList();
  }
}
