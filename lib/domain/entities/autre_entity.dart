import 'package:gestion_archive/domain/entities/document_entity.dart';

class AutreEntity extends DocumentEntity {
  final String? categorie;
  final String? description;
  final String? dateCreation;

  const AutreEntity({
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
    this.categorie,
    this.description,
    this.dateCreation,
  });

  @override
  List<Object?> get props => [
    ...super.props,
    categorie,
    description,
    dateCreation,
  ];
}
