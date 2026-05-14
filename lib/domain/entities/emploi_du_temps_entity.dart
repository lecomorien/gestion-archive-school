import 'package:equatable/equatable.dart';

class EmploiDuTempsEntity extends Equatable {
  final int? id;
  final int? etudiantApi;
  final String? jour;
  final String? heureDebut;
  final String? heureFin;
  final int? matiereId;
  final String? matiereNom;
  final int? classeId;
  final String? classeNom;
  final int? sectionId;
  final String? sectionNom;
  final int? enseignantId;
  final String? enseignantNom;
  final String? enseignantPrenom;
  final String? createdAt;
  final String? updatedAt;

  const EmploiDuTempsEntity({
    this.id,
    this.etudiantApi,
    this.jour,
    this.heureDebut,
    this.heureFin,
    this.matiereId,
    this.matiereNom,
    this.classeId,
    this.classeNom,
    this.sectionId,
    this.sectionNom,
    this.enseignantId,
    this.enseignantNom,
    this.enseignantPrenom,
    this.createdAt,
    this.updatedAt,
  });

  factory EmploiDuTempsEntity.fromJson(Map<String, dynamic> json) {
    return EmploiDuTempsEntity(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      etudiantApi:json['id'] != null ? int.tryParse(json['id'].toString()) : null
          /* json['etudiant_id'] != null
              ? int.tryParse(json['etudiant_id'].toString())
              : null */,
      jour: json['jour'],
      heureDebut: json['heureDebut'],
      heureFin: json['heureFin'],
      matiereId: json['matiere_id'],
      matiereNom: json['matiere_nom'],
      classeId: json['classe_id'],
      classeNom: json['classe_nom'],
      sectionId: json['section_id'],
      sectionNom: json['section_nom'],
      enseignantId: json['enseignant_id'],
      enseignantNom: json['enseignant_nom'],
      enseignantPrenom: json['enseignant_prenom'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  @override
  List<Object?> get props => [
    id,
    etudiantApi,
    jour,
    heureDebut,
    heureFin,
    matiereId,
    matiereNom,
    classeId,
    classeNom,
    sectionId,
    sectionNom,
    enseignantId,
    enseignantNom,
    enseignantPrenom,
    createdAt,
    updatedAt,
  ];
}
