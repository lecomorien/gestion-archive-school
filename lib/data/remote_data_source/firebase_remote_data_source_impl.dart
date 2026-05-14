import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gestion_archive/core/errors.dart';
import 'package:gestion_archive/core/utils.dart';
import 'package:gestion_archive/data/remote_data_source/firebase_remote_data_source.dart';
import 'package:gestion_archive/data/remote_data_source/models/role_model.dart';
import 'package:gestion_archive/data/remote_data_source/models/user_model.dart';
import 'package:gestion_archive/domain/entities/autre_entity.dart';
import 'package:gestion_archive/domain/entities/bulletin_entity.dart';
import 'package:gestion_archive/domain/entities/certificat_entity.dart';
import 'package:gestion_archive/domain/entities/diplome_entity.dart';
import 'package:gestion_archive/domain/entities/document_entity.dart';
import 'package:gestion_archive/domain/entities/etiquette_entity.dart';
import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/domain/entities/offre_entity.dart';
import 'package:gestion_archive/domain/entities/type_abonnement_entity.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/injection_container.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

class FirebaseRemoteDataSourceImpl extends FirebaseRemoteDataSource {
  final FirebaseFirestore firebaseFirestore;
  final FirebaseAuth firebaseAuth;
  final GoogleSignIn googleSignIn;
  final http.Client client;

  FirebaseRemoteDataSourceImpl(
    this.firebaseFirestore,
    this.firebaseAuth,
    this.googleSignIn,
    this.client,
  );

  @override
  Future<void> forgotPassword(String email) async {
    await firebaseAuth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<bool> isEmailUnique(String email) async {
    final querySnapshot =
        await firebaseFirestore
            .collection("users")
            .where("email", isEqualTo: email)
            .get();

    final bool isUnique = querySnapshot.docs.isEmpty;
    return isUnique;
  }

  @override
  Future<void> getCreateCurrentUser(UserEntity user) async {
    final userCollection = firebaseFirestore.collection("users");

    final uid = await getCurrentUId();
    final userDoc = await userCollection.doc(uid).get();

    final newUser =
        UserModel(
          id: uid,
          lastName: user.lastName,
          firstName: user.firstName,
          username: user.username,
          birthDate: user.birthDate,
          phone: user.phone,
          email: user.email,
          roleId: user.roleId,
          password: user.password,
          photo: user.photo,
          stripeCustomerId: "",
        ).toDocument();

    if (!userDoc.exists) {
      await userCollection.doc(uid).set(newUser);
    } else {
      await userCollection.doc(uid).update(newUser);
    }
  }

  @override
  Future<String> getCurrentUId() async {
    final user = firebaseAuth.currentUser;
    if (user == null) {
      throw Exception("Aucun utilisateur connecté");
    }
    return user.uid;
  }

  @override
  Future<String> googleAuth() async {
    final usersCollection = firebaseFirestore.collection("users");

    try {
      final GoogleSignInAccount? account = await googleSignIn.signIn();
      if (account == null) {
        throw AppException(message: "Connexion annulée par l'utilisateur.");
      }

      final GoogleSignInAuthentication googleAuth =
          await account.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final information =
          (await firebaseAuth.signInWithCredential(credential)).user;
      if (information == null) {
        throw AppException(
          message: "Utilisateur non trouvé après connexion Google.",
        );
      }
      final uid = firebaseAuth.currentUser!.uid;
      final userDoc = await usersCollection.doc(uid).get();

      if (!userDoc.exists) {
        var newUser =
            UserModel(
              email: information.email!,
              firstName: information.displayName?.split(' ').last ?? '',
              lastName: information.displayName?.split(' ').first ?? '',
              phone: information.phoneNumber,
              photo: information.photoURL,
              id: uid,
              password: '',
              roleId: null,
              isVerified: true,
            ).toDocument();

        await usersCollection.doc(uid).set(newUser);
      }
      return uid;
    } catch (e) {
      throw handleFirebaseAuthError(e);
    }
  }

  @override
  Future<bool> isSignIn() async => firebaseAuth.currentUser?.uid != null;

  @override
  Future<void> signIn(UserEntity user) async {
    try {
      await firebaseAuth.signInWithEmailAndPassword(
        email: user.email!,
        password: user.password!,
      );
      final users = FirebaseAuth.instance.currentUser;
      final idToken = await users?.getIdToken();
    } catch (e) {
      throw handleFirebaseAuthError(e);
    }
  }

  @override
  Future<void> signOut() async {
    await googleSignIn.signOut();
    await firebaseAuth.signOut();
  }

  @override
  Future<void> signUp(UserEntity user) async {
    await firebaseAuth.createUserWithEmailAndPassword(
      email: user.email!,
      password: user.password!,
    );
  }

  @override
  Future<List<RoleModel>> getRoles() async {
    try {
      final querySnapshot = await firebaseFirestore.collection("roles").get();
      if (querySnapshot.docs.isEmpty) {
        throw AppException(
          message: "Aucun rôle trouvé dans la collection 'roles'.",
        );
      }
      return querySnapshot.docs
          .map((doc) => RoleModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw AppException(
        message: "Erreur lors de la récupération des rôles : ${e.toString()}",
      );
    }
  }

  @override
  Future<String> generateVerificationCode(String email) async {
    final code = (Random().nextInt(9999) + 1000).toString();
    await firebaseFirestore.collection("reset_codes").doc(email).set({
      "code": code,
      "createdAt": FieldValue.serverTimestamp(),
      "expiredAt":
          DateTime.now().add(Duration(seconds: 60)).microsecondsSinceEpoch,
    });

    /* await firebaseAuth.sendPasswordResetEmail(email: email); */
    return code;
  }

  @override
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final userDoc =
          await firebaseFirestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        return userDoc.data();
      }
      return null;
    } catch (e) {
      throw AppException(
        message: "Erreur lors de la récupération des données utilisateur : $e",
      );
    }
  }

  @override
  User? getCurrentUser() {
    return firebaseAuth.currentUser;
  }

  @override
  Future<void> getUpdateUser(UserEntity user) async {
    try {
      /* if (user.userId == null) {
        throw Exception("L'ID de l'utilisateur ne peut pas être null");
      }
      if (user.lastName == null) {
        throw Exception("Le nom de famille est obligatoire");
      } */

      final Map<String, dynamic> data = {
        'lastName': user.lastName,
        if (user.firstName != null) 'firstName': user.firstName,
        if (user.username != null) 'username': user.username,
        if (user.birthDate != null) 'birthDate': user.birthDate,
        if (user.phone != null) 'phone': user.phone,
        if (user.email != null) 'email': user.email,
        if (user.roleId != null) 'roleId': user.roleId,
        if (user.password != null) 'password': user.password,
        if (user.photo != null) 'photo': user.photo,
        if (user.stripeCustomerId != null) 'stripeCustomerId': user.stripeCustomerId,
      };

      await firebaseFirestore.collection('users').doc(user.id).update(data);
    } catch (e) {
      throw Exception("Erreur lors de la mise à jour de l'utilisateur : $e");
    }
  }

  @override
  Future<void> completeProfile(UserEntity user) async {
    try {
      if (user.id == null || user.password!.isEmpty || user.roleId == null) {
        throw AppException(message: "UID, mot de passe ou rôle manquant");
      }

      final currentUser = firebaseAuth.currentUser;

      if (currentUser == null) {
        throw AppException(message: "Utilisateur non connecté");
      }
      if (currentUser.uid != user.id) {
        throw AppException(
          message:
              "UID incorrect : attendu ${currentUser.uid}, reçu ${user.id}",
        );
      }

      await currentUser.updatePassword(user.password!);

      await firebaseFirestore.collection('users').doc(user.id).update({
        'password': user.password!,
        'roleId': user.roleId,
      });
    } catch (e) {
      throw AppException(
        message: "Erreur lors de la mise à jour du profil : $e",
      );
    }
  }

  @override
  Future<UserEntity?> getUserById(String uid) async {
    try {
      final doc = await firebaseFirestore.collection("users").doc(uid).get();
      if (doc.exists) {
        return UserEntity.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception("Erreur lors de la récupération de l'utilisateur : $e");
    }
  }

  // etudiant

  @override
  Future<void> createEtudiant(EtudiantEntity etudiant) async {
    try {
      final uid = await getCurrentUId();
      await firebaseFirestore.collection('etudiants').doc(etudiant.id).set({
        'id': etudiant.id,
        'etudiantApi': etudiant.etudiantApi,
        'lastName': etudiant.lastName?.toLowerCase(),
        'firstName': etudiant.firstName?.toLowerCase(),
        'username': etudiant.username,
        'birthDate': etudiant.birthDate,
        'phone': etudiant.phone,
        'email': etudiant.email,
        'userId': uid,
        'etablissementId': etudiant.etablissementId,
        'niveauId': etudiant.niveauId,
        'classeId': etudiant.classeId,
        'sectionId': etudiant.sectionId,
        'photo': etudiant.photo,
        'active': true,
      });
      if (etudiant.etudiantApi != null) {
        final laravelIdString = etudiant.etudiantApi.toString();
        final documents = await sl<FirebaseRemoteDataSource>()
            .getDocumentsByEtudiant(laravelIdString);
        for (var doc in documents) {
          final docId =
              FirebaseFirestore.instance.collection('documents').doc().id;
          await firebaseFirestore.collection('documents').doc(docId).set({
            'id': docId,
            'etudiantApi': etudiant.etudiantApi,
            'libelleDocument': doc.libelleDocument,
            'fichierUrl': doc.fichierUrl,
            'dateAjout': DateTime.now().toIso8601String(),
            'etudiantId': etudiant.id,
            'etiquetteId': doc.etiquetteId,
            'userId': uid,
            'active': true,
          });
        }
      }
    } catch (e) {
      throw Exception('Erreur lors de la création de l\'enfant : $e');
    }
  }

  @override
  Future<List<EtudiantEntity>> getEtudiantsByUserId(String userId) async {
    try {
      final querySnapshot =
          await firebaseFirestore
              .collection('etudiants')
              .where('userId', isEqualTo: userId)
              .get();
      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return EtudiantEntity(
          id: data['id'],
          etudiantApi: data['etudiantApi'],
          lastName: data['lastName'],
          firstName: data['firstName'],
          username: data['username'],
          birthDate: data['birthDate'],
          phone: data['phone'],
          email: data['email'],
          userId: data['userId'],
          etablissementId: data['etablissementId'],
          niveauId: data['niveauId'],
          classeId: data['classeId'],
          sectionId: data['sectionId'],
          photo: data['photo'],
          active: data['active'] ?? true,
        );
      }).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des enfants : $e');
    }
  }

  @override
  Future<void> deleteEtudiant(String etudiantId) async {
    try {
      await firebaseFirestore.collection("etudiants").doc(etudiantId).delete();
    } catch (e) {
      throw Exception("Errur lors de la suppression de l'enfant : $e");
    }
  }

  @override
  Future<void> updateEtudiant(EtudiantEntity etudiant) async {
    try {
      final uid = await getCurrentUId();
      final Map<String, dynamic> data = {
        'lastName': etudiant.lastName?.toLowerCase(),
        if (etudiant.firstName != null)
          'firstName': etudiant.firstName?.toLowerCase(),
        if (etudiant.username != null) 'username': etudiant.username,
        if (etudiant.birthDate != null) 'birthDate': etudiant.birthDate,
        if (etudiant.phone != null) 'phone': etudiant.phone,
        if (etudiant.email != null) 'email': etudiant.email,
        'userId': uid,
        if (etudiant.etablissementId != null)
          'etablissementId': etudiant.etablissementId,
        if (etudiant.niveauId != null) 'niveauId': etudiant.niveauId,
        if (etudiant.classeId != null) 'classeId': etudiant.classeId,
        if (etudiant.sectionId != null) 'sectionId': etudiant.sectionId,
        if (etudiant.photo != null) 'photo': etudiant.photo,
      };

      await firebaseFirestore
          .collection('etudiants')
          .doc(etudiant.id)
          .update(data);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de l\'enfant : $e');
    }
  }

  @override
  Future<EtudiantEntity?> getEtudiantById(String etudiantId) async {
    try {
      final uid = await getCurrentUId();
      final doc =
          await firebaseFirestore.collection("etudiants").doc(etudiantId).get();
      if (doc.exists) {
        final data = doc.data()!;
        return EtudiantEntity(
          /* id: etudiantId,
          etudiantApi: data['etudiantApi'], */
          userId: etudiantId,
          lastName: data['lastName'],
          firstName: data['firstName'],
          username: data['username'],
          birthDate: data['birthDate'],
          phone: data['phone'],
          email: data['email'],
          photo: data['photo'],
        );
      }
      return null;
    } catch (e) {
      throw Exception("Erreur lors de la récupération de l'enfant : $e");
    }
  }

  @override
  Future<void> deleteUser(String uid) async {
    try {
      await firebaseFirestore.collection('users').doc(uid).delete();

      final user = firebaseAuth.currentUser;
      if (user != null && user.uid == uid) {
        await user.delete();
      }
    } catch (e) {
      throw Exception("Erreur lors de la suppression du profil : $e");
    }
  }

  @override
  Future<void> cancelSubscription(String uid) async {
    try {
      await firebaseFirestore.collection('users').doc(uid).update({
        'abonnement': false,
        'date_abonnement': null,
      });
    } catch (e) {
      throw Exception("Erreur lors de la résiliation de l'abonnement : $e");
    }
  }

  @override
  Future<String> uploadProfilePhoto(File file) async {
    return "null";
  }

  @override
  Future<String> uploadProfilePhotoBytes(
    Uint8List bytes,
    String fileName,
  ) async {
    return "null"; /* await StorageProviderRemoteDataSource.uploadBytes(
      bytes: bytes,
      fileName: fileName,
    ); */
  }

  // etiquette

  @override
  Future<void> createEtiquette(EtiquetteEntity etiquette) async {
    try {
      await firebaseFirestore.collection('etiquettes').doc(etiquette.id).set({
        'id': etiquette.id,
        'libelle': etiquette.libelle,
        'date': etiquette.date,
        'userId': etiquette.userId,
        'etudiantId': etiquette.etudiantId,
      });
    } catch (_) {
      throw AppException(message: "Erreur lors de la création de l'étiquette");
    }
  }

  @override
  Future<void> deleteEtiquette(String etiquetteId) async {
    try {
      await firebaseFirestore
          .collection("etiquettes")
          .doc(etiquetteId)
          .delete();
    } catch (_) {
      throw AppException(
        message: "Erreur lors de la suppression de l'étiquette",
      );
    }
  }

  @override
  Future<List<EtiquetteEntity>> getEtiquettesByDate(String date) async {
    try {
      final querySnapshot =
          await firebaseFirestore
              .collection("etiquettes")
              .where("date", isEqualTo: date)
              .get();
      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return EtiquetteEntity(
          id: data['id'],
          libelle: data['libelle'],
          date: data['date'],
          userId: data['userId'],
          etudiantId: data['etudiantId'],
        );
      }).toList();
    } catch (_) {
      throw AppException(
        message: "Erreur lors de la récupération des étiquettes",
      );
    }
  }

  @override
  Future<List<EtiquetteEntity>> getEtiquettesByUserId(String userId) async {
    try {
      final querySnapshot =
          await firebaseFirestore
              .collection("etiquettes")
              .where("userId", isEqualTo: userId)
              .get();
      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return EtiquetteEntity(
          id: data['id'],
          libelle: data['libelle'],
          date: data['date'],
          userId: data['userId'],
          etudiantId: data['etudiantId'],
        );
      }).toList();
    } catch (_) {
      throw AppException(
        message: "Erreur lors de la récupération des étiquettes",
      );
    }
  }

  @override
  Future<List<EtiquetteEntity>> getEtiquettesById(String etiquetteId) async {
    try {
      final querySnapshot =
          await firebaseFirestore
              .collection("etiquettes")
              .where("etiquetteId", isEqualTo: etiquetteId)
              .get();
      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return EtiquetteEntity(
          id: data['id'],
          libelle: data['libelle'],
          date: data['date'],
          userId: data['userId'],
          etudiantId: data['etudiantId'],
        );
      }).toList();
    } catch (_) {
      throw AppException(
        message: "Erreur lors de la récupération des étiquettes",
      );
    }
  }

  @override
  Future<void> updateEtiquette(EtiquetteEntity etiquette) async {
    try {
      final Map<String, dynamic> data = {
        'libelle': etiquette.libelle,
        if (etiquette.date != null) 'date': etiquette.date,
        if (etiquette.userId != null) 'userId': etiquette.userId,
        if (etiquette.etudiantId != null) 'etudiantId': etiquette.etudiantId,
      };
      await firebaseFirestore
          .collection("etiquettes")
          .doc(etiquette.id)
          .update(data);
    } catch (_) {
      throw AppException(
        message: "Erreur lors de la modification de l'étiquette",
      );
    }
  }

  @override
  Future<List<EtiquetteEntity>> getEtiquettesByEtudiantId(
    String etudiantId,
  ) async {
    try {
      final querySnapshot =
          await firebaseFirestore
              .collection('etiquettes')
              .where('etudiantId', isEqualTo: etudiantId)
              .get();
      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return EtiquetteEntity(
          id: data['id'],
          libelle: data['libelle'],
          date: data['date'],
          userId: data['userId'],
          etudiantId: data['etudiantId'],
        );
      }).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des étiquettes : $e');
    }
  }

  /// documents

  @override
  Future<void> createDocument(DocumentEntity document) async {
    try {
      final data = {
        'id': document.id,
        'libelleDocument': document.libelleDocument,
        'fichierUrl': document.fichierUrl,
        'dateAjout': document.dateAjout,
        'etudiantId': document.etudiantId,
        'etiquetteId': document.etiquetteId,
        'userId': document.userId,
        'anneeScolaire': document.anneeScolaire,
        'active': true,
      };
      if (document is DiplomeEntity) {
        data.addAll({
          'typeDocument': 'Diplome',
          'niveauEtude': document.niveauEtude,
          'specialite': document.specialite,
          'etablissement': document.etablissement,
          'dateObtention': document.dateObtention,
        });
      } else if (document is BulletinEntity) {
        data.addAll({
          'typeDocument': 'Bulletin',
          'classe': document.classe,
          'periode': document.periode,
        });
      } else if (document is CertificatEntity) {
        data.addAll({
          'typeDocument': 'Certificat',
          'emetteur': document.emetteur,
          'delivranceDate': document.dateDelivrance,
          'typeCertificat': document.typeCertificat,
        });
      } else if (document is AutreEntity) {
        data.addAll({
          'typeDocument': 'Autre',
          'categorie': document.categorie,
          'description': document.description,
          'dateCreation': document.dateCreation,
        });
      }
      await firebaseFirestore
          .collection('documents')
          .doc(document.id?.toString())
          .set(data);
    } catch (_) {
      throw AppException(message: 'Erreur lors de la création du document');
    }
  }

  @override
  Future<List<DocumentEntity>> getDocumentsByEtudiant(String etudiantId) async {
    try {
      final querySnapshot =
          await firebaseFirestore
              .collection('documents')
              .where('etudiantId', isEqualTo: etudiantId)
              .where('active', isEqualTo: true)
              .get();
      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        final type = data['typeDocument'];
        switch (type) {
          case 'Diplome':
            return DiplomeEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              niveauEtude: data['niveauEtude'],
              specialite: data['specialite'],
              etablissement: data['etablissement'],
              dateObtention: data['dateObtention'],
              anneeScolaire: data['anneeScolaire'],
            );
          case 'Bulletin':
            return BulletinEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              classe: data['classe'],
              periode: data['periode'],
              anneeScolaire: data['anneeScolaire'],
            );
          case 'Certificat':
            return CertificatEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              emetteur: data['emetteur'],
              dateDelivrance: data['dateDelivrance'],
              typeCertificat: data['typeCertificat'],

              anneeScolaire: data['anneeScolaire'],
            );
          case 'Autre':
            return AutreEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              categorie: data['categorie'],
              description: data['description'],
              dateCreation: data['dateCreation'],
              anneeScolaire: data['anneeScolaire'],
            );
          default:
            return DocumentEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              anneeScolaire: data['anneeScolaire'],
            );
        }
      }).toList();
    } catch (_) {
      throw AppException(
        message: 'Erreur lors de la récupération des documents',
      );
    }
  }

  @override
  Future<void> updateDocument(DocumentEntity document) async {
    try {
      final data = {
        'libelleDocument': document.libelleDocument,
        'fichierUrl': document.fichierUrl,
        'dateAjout': document.dateAjout,
        'etudiantId': document.etudiantId,
        'etiquetteId': document.etiquetteId,
        'userId': document.userId,
        'anneeScolaire': document.anneeScolaire,
      };
      if (document is DiplomeEntity) {
        data.addAll({
          'typeDocument': 'Diplome',
          'niveauEtude': document.niveauEtude,
          'specialite': document.specialite,
          'etablissement': document.etablissement,
          'dateObtention': document.dateObtention,
        });
      } else if (document is BulletinEntity) {
        data.addAll({
          'typeDocument': 'Bulletin',
          'classe': document.classe,
          'periode': document.periode,
        });
      } else if (document is CertificatEntity) {
        data.addAll({
          'typeDocument': 'Certificat',
          'emetteur': document.emetteur,
          'dateDelivrance': document.dateDelivrance,
          'typeCertificat': document.typeCertificat,
        });
      } else if (document is AutreEntity) {
        data.addAll({
          'typeDocument': 'Autre',
          'categorie': document.categorie,
          'description': document.description,
          'dateCreation': document.dateCreation,
        });
      }
      await firebaseFirestore
          .collection('documents')
          .doc(document.id)
          .update(data);
    } catch (_) {
      throw AppException(message: 'Erreur lors de la mise à jour du document');
    }
  }

  @override
  Future<void> deleteDocument(String id) async {
    try {
      await firebaseFirestore.collection('documents').doc(id).delete();
    } catch (_) {
      throw AppException(message: 'Erreur lors de la suppression du document');
    }
  }

  @override
  Future<List<DocumentEntity>> getDocumentsByDate(String date) async {
    try {
      final querySnapshot =
          await firebaseFirestore
              .collection('documents')
              .where('dateAjout', isEqualTo: date)
              .where('active', isEqualTo: true)
              .get();
      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        final type = data['typeDocument'];
        switch (type) {
          case 'Diplome':
            return DiplomeEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              niveauEtude: data['niveauEtude'],
              specialite: data['specialite'],
              etablissement: data['etablissement'],
              dateObtention: data['dateObtention'],
              anneeScolaire: data['anneeScolaire'],
            );
          case 'Bulletin':
            return BulletinEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              classe: data['classe'],
              periode: data['periode'],
              anneeScolaire: data['anneeScolaire'],
            );
          case 'Certificat':
            return CertificatEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              emetteur: data['emetteur'],
              dateDelivrance: data['dateDelivrance'],
              typeCertificat: data['typeCertificat'],
              anneeScolaire: data['anneeScolaire'],
            );
          case 'Autre':
            return AutreEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              categorie: data['categorie'],
              description: data['description'],
              dateCreation: data['dateCreation'],
              anneeScolaire: data['anneeScolaire'],
            );
          default:
            return DocumentEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              anneeScolaire: data['anneeScolaire'],
            );
        }
      }).toList();
    } catch (_) {
      throw AppException(
        message: 'Erreur lors de la récupération des documents',
      );
    }
  }

  @override
  Future<List<DocumentEntity>> getDocumentsByEtiquette(
    String etiquetteId,
  ) async {
    try {
      final querySnapshot =
          await firebaseFirestore
              .collection('documents')
              .where('etiquetteId', isEqualTo: etiquetteId)
              .where('active', isEqualTo: true)
              .get();
      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        final type = data['typeDocument'];
        switch (type) {
          case 'Diplome':
            return DiplomeEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              niveauEtude: data['niveauEtude'],
              specialite: data['specialite'],
              etablissement: data['etablissement'],
              dateObtention: data['dateObtention'],
              anneeScolaire: data['anneeScolaire'],
            );
          case 'Bulletin':
            return BulletinEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              classe: data['classe'],
              periode: data['periode'],
              anneeScolaire: data['anneeScolaire'],
            );
          case 'Certificat':
            return CertificatEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              emetteur: data['emetteur'],
              dateDelivrance: data['dateDelivrance'],
              typeCertificat: data['typeCertificat'],
              anneeScolaire: data['anneeScolaire'],
            );
          case 'Autre':
            return AutreEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              categorie: data['categorie'],
              description: data['description'],
              dateCreation: data['dateCreation'],
              anneeScolaire: data['anneeScolaire'],
            );
          default:
            return DocumentEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              anneeScolaire: data['anneeScolaire'],
            );
        }
      }).toList();
    } catch (_) {
      throw AppException(
        message: 'Erreur lors de la récupération des documents',
      );
    }
  }

  @override
  Future<List<DocumentEntity>> getDocumentsByUser(String userId) async {
    try {
      final querySnapshot =
          await firebaseFirestore
              .collection('documents')
              .where('userId', isEqualTo: userId)
              .where('active', isEqualTo: true)
              .get();
      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        final type = data['typeDocument'];
        switch (type) {
          case 'Diplome':
            return DiplomeEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              niveauEtude: data['niveauEtude'],
              specialite: data['specialite'],
              etablissement: data['etablissement'],
              dateObtention: data['dateObtention'],
              anneeScolaire: data['anneeScolaire'],
            );
          case 'Bulletin':
            return BulletinEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              classe: data['classe'],
              periode: data['periode'],
              anneeScolaire: data['anneeScolaire'],
            );
          case 'Certificat':
            return CertificatEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              emetteur: data['emetteur'],
              dateDelivrance: data['dateDelivrance'],
              typeCertificat: data['typeCertificat'],
              anneeScolaire: data['anneeScolaire'],
            );
          case 'Autre':
            return AutreEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              typeDocument: data['typeDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              categorie: data['categorie'],
              description: data['description'],
              dateCreation: data['dateCreation'],
              anneeScolaire: data['anneeScolaire'],
            );
          default:
            return DocumentEntity(
              id: data['id'],
              libelleDocument: data['libelleDocument'],
              fichierUrl: data['fichierUrl'],
              dateAjout: data['dateAjout'],
              etudiantId: data['etudiantId'],
              etiquetteId: data['etiquetteId'],
              userId: data['userId'],
              anneeScolaire: data['anneeScolaire'],
            );
        }
      }).toList();
    } catch (_) {
      throw AppException(
        message: 'Erreur lors de la récupération des documents',
      );
    }
  }

  @override
  Future<List<TypeAbonnementEntity>> getAllTypeAbonnements() async {
    try {
      final querySnapshot =
          await firebaseFirestore.collection("type_abonnements").get();
      if (querySnapshot.docs.isEmpty) {
        throw AppException(
          message: "Aucun type trouvé dans la collection 'type abonnements'.",
        );
      }
      return querySnapshot.docs
          .map((doc) => TypeAbonnementEntity.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw AppException(
        message:
            "Erreur lors de la récupération des type abonnements : ${e.toString()}",
      );
    }
  }

  @override
  Future<List<OffreEntity>> getOffres() async {
    try {
      final querySnapshot = await firebaseFirestore.collection("offres").get();
      if (querySnapshot.docs.isEmpty) {
        throw AppException(
          message: "Aucun offre trouvé dans la collection 'offres'.",
        );
      }
      return querySnapshot.docs
          .map((doc) => OffreEntity.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw AppException(
        message: "Erreur lors de la récupération des offres : ${e.toString()}",
      );
    }
  }
}
