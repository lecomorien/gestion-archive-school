import 'package:gestion_archive/domain/entities/etudiant_entity.dart';

class EtudiantModel {
  final String? id;
  final int? etudiantApi;
  final String? lastName;
  final String? firstName;
  final String? username;
  final String? birthDate;
  final String? phone;
  final String? email;
  final String? userId;
  final String? etablissementId;
  final String? niveauId;
  final String? classeId;
  final String? sectionId;
  final String? photo;

  EtudiantModel({
    required this.id,
    required this.etudiantApi,
    required this.lastName,
    required this.firstName,
    required this.username,
    required this.birthDate,
    required this.phone,
    required this.email,
    required this.userId,
    required this.etablissementId,
    required this.niveauId,
    required this.classeId,
    required this.sectionId,
    required this.photo,
  });

  factory EtudiantModel.fromMap(Map<String, dynamic> map) {
    return EtudiantModel(
      id: map['id'],
      etudiantApi: map['etudiantIdApi'],
      lastName: map['lastName'],
      firstName: map['firstName'],
      username: map['username'],
      birthDate: map['birthDate'],
      phone: map['phone'],
      email: map['email'],
      userId: map['userId'],
      etablissementId: map['etablissementId'],
      niveauId: map['niveauId'],
      classeId: map['classeId'],
      sectionId: map['sectionId'],
      photo: map['photo'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'etudiantApi': etudiantApi,
      'lastName': lastName,
      'firstName': firstName,
      'username': username,
      'birthDate': birthDate,
      'phone': phone,
      'email': email,
      'userId': userId,
      'etablissementId': etablissementId,
      'niveauId': niveauId,
      'classeId': classeId,
      'sectionId': sectionId,
      'photo': photo,
    };
  }

  EtudiantEntity toEntity() {
    return EtudiantEntity(
      id: id,
      etudiantApi: etudiantApi,
      lastName: lastName,
      firstName: firstName,
      username: username,
      birthDate: birthDate,
      phone: phone,
      email: email,
      userId: userId,
      etablissementId: etablissementId,
      niveauId: niveauId,
      classeId: classeId,
      sectionId: sectionId,
      photo: photo,
    );
  }

  factory EtudiantModel.fromEntity(EtudiantEntity etudiantEntity) {
    return EtudiantModel(
      id: etudiantEntity.id,
      etudiantApi: etudiantEntity.etudiantApi,
      lastName: etudiantEntity.lastName,
      firstName: etudiantEntity.firstName,
      username: etudiantEntity.username,
      birthDate: etudiantEntity.birthDate,
      phone: etudiantEntity.phone,
      email: etudiantEntity.email,
      userId: etudiantEntity.userId,
      etablissementId: etudiantEntity.etablissementId,
      niveauId: etudiantEntity.niveauId,
      classeId: etudiantEntity.classeId,
      sectionId: etudiantEntity.sectionId,
      photo: etudiantEntity.photo,
    );
  }
}
