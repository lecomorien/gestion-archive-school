class OffreEntity {
  final String id;
  final String libelle;
  final double prix;
  final String description;
  final List<String> avantage;
  final String typeAbonnementId;
  final bool isActive;
  final String? linkMensuel;
  final String? linkAnnuel;

  OffreEntity({
    required this.id,
    required this.libelle,
    required this.prix,
    required this.description,
    required this.avantage,
    required this.typeAbonnementId,
    this.isActive = true,
    this.linkMensuel,
    this.linkAnnuel,
  });

  factory OffreEntity.fromJson(Map<String, dynamic> json) {
    return OffreEntity(
      id: json['id'] ?? '',
      libelle: json['libelle'] ?? '',
      prix: double.tryParse(json['prix'].toString()) ?? 0.0,
      description: json['description'] ?? '',
      avantage:
          (json['avantage'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [] /* json['avantage'] ?? '' */,
      typeAbonnementId: json['typeAbonnementId'] ?? '',
      isActive: json['isActive'],
      linkMensuel: json['linkMensuel'],
      linkAnnuel: json['linkAnnuel'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'libelle': libelle,
      'prix': prix,
      'description': description,
      'avantage': avantage,
      'typeAbonnementId': typeAbonnementId,
      'isActive': isActive,
      'linkMensuel': linkMensuel,
      'linkAnnuel':linkAnnuel
    };
  }

  factory OffreEntity.fromMap(Map<String, dynamic> map) {
    return OffreEntity(
      id: map['id'] ?? '',
      libelle: map['libelle'] ?? '',
      prix: double.tryParse(map['prix'].toString()) ?? 0.0,
      description: map['description'] ?? '',
      avantage:
          (map['avantage'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [] /* map['avantage'] ?? '' */,
      typeAbonnementId: map['typeAbonnementId'] ?? '',
      isActive: map['isActive'],
      linkMensuel: map['linkMensuel'],
      linkAnnuel: map['linkAnnuel'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'libelle': libelle,
      'prix': prix,
      'description': description,
      'avantage': avantage,
      'typeAbonnementId': typeAbonnementId,
      'isActive': isActive,
      'linkMensuel':linkMensuel,
      'linkAnnuel':linkAnnuel,
    };
  }

  OffreEntity toEntity() {
    return OffreEntity(
      id: id,
      libelle: libelle,
      prix: prix,
      description: description,
      avantage: avantage,
      typeAbonnementId: typeAbonnementId,
      isActive: isActive,
      linkMensuel: linkMensuel,
      linkAnnuel: linkAnnuel,
    );
  }

  factory OffreEntity.fromEntity(OffreEntity entity) {
    return OffreEntity(
      id: entity.id,
      libelle: entity.libelle,
      prix: entity.prix,
      description: entity.description,
      avantage: entity.avantage,
      typeAbonnementId: entity.typeAbonnementId,
      isActive: entity.isActive,
      linkMensuel: entity.linkMensuel,
      linkAnnuel: entity.linkAnnuel,
    );
  }
}
