import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

class EtudiantEntity extends Equatable {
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
  final bool? active;
  final List<dynamic>? documents;
  final List<dynamic>? etiquettes;

  const EtudiantEntity({
    this.id,
    this.etudiantApi,
    this.lastName,
    this.firstName,
    this.username,
    this.birthDate,
    this.phone,
    this.email,
    this.userId,
    this.etablissementId,
    this.niveauId,
    this.classeId,
    this.sectionId,
    this.photo,
    this.active = true,
    this.documents,
    this.etiquettes,
  });

  EtudiantEntity copyWith({
    String? id,
    int? etudiantApi,
    String? lastName,
    String? firstName,
    String? username,
    String? bithDate,
    String? phone,
    String? email,
    String? userId,
    String? etablissementId,
    String? niveauId,
    String? classeId,
    String? sectionId,
    String? photo,
    String? birthDate,
    bool? active,
    List<dynamic>? documents,
    List<dynamic>? etiquettes,
  }) {
    return EtudiantEntity(
      id: id ?? this.id,
      etudiantApi: etudiantApi ?? this.etudiantApi,
      lastName: lastName ?? this.lastName,
      firstName: firstName ?? this.firstName,
      username: username ?? this.username,
      birthDate: birthDate ?? this.birthDate,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      userId: userId ?? this.userId,
      etablissementId: etablissementId ?? this.etablissementId,
      niveauId: niveauId ?? this.niveauId,
      classeId: classeId ?? this.classeId,
      sectionId: sectionId ?? this.sectionId,
      photo: photo ?? this.phone,
      active: active ?? this.active,
      documents: documents ?? this.documents,
      etiquettes: etiquettes ?? this.etiquettes,
    );
  }

  Map<String, dynamic> toJson() {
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
      'active' : active,
      'documents': documents,
      'etiquettes': etiquettes,
    };
  }

  factory EtudiantEntity.fromJson(Map<String, dynamic> json) {
    return EtudiantEntity(
      id: json['id']?.toString(),
      etudiantApi: json['id'] as int?,
      lastName: json['lastName'],
      firstName: json['firstName'],
      username: json['username'],
      birthDate: json['birthDate'],
      phone: json['phone'],
      email: json['email'],
      userId: json['user_id']?.toString(),
      etablissementId: json['etablissement_id']?.toString(),
      niveauId: json['niveau_id']?.toString(),
      classeId: json['classe_id']?.toString(),
      sectionId: json['section_id']?.toString(),
      photo: json['photo'],
      active: json['active'],
      documents: json['documents'] as List<dynamic>?,
      etiquettes: json['etiquettes'] as List<dynamic>?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    etudiantApi,
    lastName,
    firstName,
    username,
    birthDate,
    phone,
    email,
    userId,
    etablissementId,
    niveauId,
    classeId,
    sectionId,
    photo,
    active,
    documents,
    etiquettes,
  ];
}
