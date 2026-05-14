import 'package:gestion_archive/domain/entities/document_entity.dart';

class DiplomeEntity extends DocumentEntity {
  final String? niveauEtude;
  final String? specialite;
  final String? etablissement;
  final String? dateObtention;

  const DiplomeEntity({
    super.id,
    super.libelleDocument,
    super.typeDocument,
    super.fichierUrl,
    super.dateAjout,
    super.etudiantId,
    super.etiquetteId,
    super.userId,
    super.etudiantApi,
    super.anneeScolaire,
    super.active,
    this.niveauEtude,
    this.specialite,
    this.etablissement,
    this.dateObtention,
  });

  @override
  List<Object?> get props => [
    ...super.props,
    niveauEtude,
    specialite,
    etablissement,
    dateObtention,
  ];
}
