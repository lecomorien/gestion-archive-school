import 'package:gestion_archive/domain/entities/document_entity.dart';

class CertificatEntity extends DocumentEntity {
  final String? emetteur;
  final String? typeCertificat;
  final String? dateDelivrance;

  const CertificatEntity({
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
    this.emetteur,
    this.typeCertificat,
    this.dateDelivrance,
  });

  @override
  List<Object?> get props => [
    ...super.props,
    emetteur,
    typeCertificat,
    dateDelivrance,
  ];
}
