import 'package:equatable/equatable.dart';

class DocumentEntity extends Equatable {
  final String? id;
  final String? libelleDocument;
  final String? typeDocument;
  final String? fichierUrl;
  final String? dateAjout;
  final String? userId;

  final String? etudiantId;
  final String? etiquetteId;
  final bool active;
  
  final String? anneeScolaire;
  final int? etudiantApi;

  const DocumentEntity({
    this.id,
    this.libelleDocument,
    this.typeDocument,
    this.fichierUrl,
    this.dateAjout,
    this.etudiantId,
    this.etiquetteId,
    this.userId,
    this.active = true,
    this.etudiantApi,
    this.anneeScolaire,
  });

  DocumentEntity copyWith({
    String? id,
    String? libelleDocument,
    String? typeDocument,
    String? fichierUrl,
    String? dateAjout,
    String? etudiantId,
    String? etiquetteId,
    String? userId,
    bool? active,
    int? etudiantApi,
    String? anneeScolaire
  }) {
    return DocumentEntity(
      id: id ?? this.id,
      libelleDocument: libelleDocument ?? this.libelleDocument,
      typeDocument: typeDocument ?? this.typeDocument,
      fichierUrl: fichierUrl ?? this.fichierUrl,
      dateAjout: dateAjout ?? this.dateAjout,
      etudiantId: etudiantId ?? this.etudiantId,
      etiquetteId: etiquetteId ?? this.etiquetteId,
      userId: userId ?? this.userId,
      active: active ?? this.active,
      etudiantApi: etudiantApi ?? this.etudiantApi,
      anneeScolaire: anneeScolaire ?? this.anneeScolaire,
    );
  }

  @override
  List<Object?> get props => [
    id,
    libelleDocument,
    typeDocument,
    fichierUrl,
    dateAjout,
    etudiantId,
    etiquetteId,
    userId,
    active,
    etudiantApi,
    anneeScolaire,
  ];
}
