import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gestion_archive/domain/entities/etiquette_entity.dart';

class EtiquetteModel extends EtiquetteEntity {
  const EtiquetteModel({
    super.userId,
    super.libelle,
    super.date,
    super.id,
    super.etudiantId
  });

  factory EtiquetteModel.fromJson(Map<String, dynamic> json) {
    return EtiquetteModel(
      id: json['id'],
      libelle: json['libelle'],
      date: json['date'],
      userId: json['userId'],
      etudiantId : json['etudiantId'],
    );
  }

  factory EtiquetteModel.fromSnapshot(DocumentSnapshot snapshot) {
    return EtiquetteModel(
      id: snapshot.get('id'),
      libelle: snapshot.get('libelle'),
      date: snapshot.get('date'),
      userId: snapshot.get('userId'),
      etudiantId : snapshot.get('etudiantId'),
    );
  }

  Map<String, dynamic> toDocument() {
    return {
      'id': id,
      'libelle': libelle,
      'date': date,
      'userId': userId,
      'etudiantId' : etudiantId,
    };
  }
}
