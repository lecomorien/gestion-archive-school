import 'package:gestion_archive/domain/entities/document_entity.dart';

class BulletinEntity extends DocumentEntity {
  final String? classe;
  final String? periode;

  const BulletinEntity({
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
    this.classe,
    this.periode,
  });

  @override
  List<Object?> get props => [
    ...super.props, 
    classe, 
    periode, 
    anneeScolaire
  ];
}
