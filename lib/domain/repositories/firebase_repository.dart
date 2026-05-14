import 'package:firebase_auth/firebase_auth.dart';
import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/domain/entities/offre_entity.dart';
import 'package:gestion_archive/domain/entities/role.dart';
import 'package:gestion_archive/domain/entities/type_abonnement_entity.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';

abstract class FirebaseRepository {
  Future<void> getCreateCurrentUser(UserEntity user);
  Future<String> googleAuth();
  Future<void> forgotPassword(String email);
  Future<String> generateVerificationCode(String email);

  Future<bool> isSignIn();
  Future<void> signIn(UserEntity user);
  Future<void> signUp(UserEntity user);
  Future<void> signOut();
  Future<void> getUpdateUser(UserEntity user);
  Future<String> getCurrentUId();
  Future<List<Role>> getRoles();
  Future<List<OffreEntity>> getOffres();
  Future<List<TypeAbonnementEntity>> getAllTypeAbonnements();
  Future<bool> isEmailUnique(String email);
  Future<User?> getCurrentUser();
  Future<Map<String, dynamic>?> getUserData(String uid);
  Future<void> completeProfile(UserEntity user);
  Future<UserEntity?> getUserById(String uid);
  Future<void> deleteUser(String uid);
  
  /// Partie pour l'etudiant
  Future<void> createEtudiant(EtudiantEntity etudiant);
  Future<List<EtudiantEntity>> getEtudiantsByUserId(String userId);
  Future<void> deleteEtudiant(String etudiantId);
  Future<void> updateEtudiant(EtudiantEntity etudiant);
  Future<EtudiantEntity?> getEtudiantById(String etudiantId);


}
