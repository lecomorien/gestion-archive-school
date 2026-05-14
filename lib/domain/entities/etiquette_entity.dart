import 'package:equatable/equatable.dart';

class EtiquetteEntity extends Equatable {
  final String? id;
  final String? libelle;
  final String? date;
  final String? userId;
  final String? etudiantId;

  const EtiquetteEntity({
    this.id,
    this.libelle,
    this.date,
    this.userId,
    this.etudiantId,
  });

  EtiquetteEntity copyWith({
    String? id,
    String? libelle,
    String? date,
    String? userId,
    String? etudiantId,
  }) {
    return EtiquetteEntity(
      id: id ?? this.id,
      libelle: libelle ?? this.libelle,
      date: date ?? this.date,
      userId: userId ?? this.userId,
      etudiantId: etudiantId ?? this.etudiantId
    );
  }

  @override
  List<Object?> get props => [
        id,
        libelle,
        date,
        userId,
        etudiantId,
      ];

  factory EtiquetteEntity.fromJson(Map<String, dynamic> json) {
    return EtiquetteEntity(
      id: json['id']?.toString(),
      libelle: json['libelle'],
      date: json['date'],
      userId: json['user_id'],
      etudiantId: json['etudiant_id'],
    );
  }
}