import 'package:equatable/equatable.dart';

class EvenementScolaireEntity extends Equatable {
  final int id;
  final String titre;
  final String? description;
  final DateTime date;
  final String type;
  final int etudiantId;

  const EvenementScolaireEntity({
    required this.id,
    required this.titre,
    this.description,
    required this.date,
    required this.type,
    required this.etudiantId,
  });

  factory EvenementScolaireEntity.fromJson(Map<String, dynamic> json) {
    return EvenementScolaireEntity(
      id: json['id'] as int,
      titre: json['titre'] as String,
      description: json['description'] as String?,
      date: DateTime.parse(json['date'] as String),
      type: json['type'] as String,
      etudiantId: json['etudiant_id'] as int,
    );
  }

  @override
  List<Object?> get props => [id, titre, description, date, type, etudiantId];
}