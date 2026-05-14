import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:gestion_archive/data/remote_data_source/models/role_model.dart';
import 'package:gestion_archive/domain/entities/document_entity.dart';
import 'package:gestion_archive/domain/entities/etiquette_entity.dart';
import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/domain/entities/offre_entity.dart';
import 'package:gestion_archive/domain/entities/type_abonnement_entity.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';

abstract class FirebaseRemoteDataSource {
  User? getCurrentUser();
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
  Future<List<RoleModel>> getRoles();
  Future<bool> isEmailUnique(String email);
  Future<List<OffreEntity>> getOffres();
  Future<List<TypeAbonnementEntity>> getAllTypeAbonnements();

  Future<Map<String, dynamic>?> getUserData(String uid);
  Future<void> completeProfile(UserEntity user);
  Future<UserEntity?> getUserById(String uid);
  Future<void> deleteUser(String uid);
  Future<String> uploadProfilePhoto(File file);
  Future<String> uploadProfilePhotoBytes(Uint8List bytes, String fileName);

  Future<void> createEtudiant(EtudiantEntity etudiant);
  Future<List<EtudiantEntity>> getEtudiantsByUserId(String userId);
  Future<void> deleteEtudiant(String etudiantId);
  Future<void> updateEtudiant(EtudiantEntity etudiant);
  Future<EtudiantEntity?> getEtudiantById(String etudiantId);
  /* Stream<List<UserEntity>> getAllUsers(); */

  // abonnement
  Future<void> cancelSubscription(String uid);

  //etiquette
  Future<void> createEtiquette(EtiquetteEntity etiquette);
  Future<List<EtiquetteEntity>> getEtiquettesByUserId(String userId);
  Future<List<EtiquetteEntity>> getEtiquettesById(String etiquetteId);
  Future<List<EtiquetteEntity>> getEtiquettesByDate(String date);
  Future<void> deleteEtiquette(String etiquetteId);
  Future<void> updateEtiquette(EtiquetteEntity etiquette);
  Future<List<EtiquetteEntity>> getEtiquettesByEtudiantId(String etudiantId);

  // documents
  Future<void> createDocument(DocumentEntity document);
  Future<void> updateDocument(DocumentEntity document);
  Future<void> deleteDocument(String idDoc);
  Future<List<DocumentEntity>> getDocumentsByEtudiant(String etudiantId);
  Future<List<DocumentEntity>> getDocumentsByUser(String userId);
  Future<List<DocumentEntity>> getDocumentsByEtiquette(String etiquetteId);
  Future<List<DocumentEntity>> getDocumentsByDate(String date);

}
