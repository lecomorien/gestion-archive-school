class TypeAbonnementEntity {
  final String id;
  final String libelle;

  TypeAbonnementEntity({
    required this.id,
    required this.libelle,
  });

  factory TypeAbonnementEntity.fromJson(Map<String, dynamic> json) {
    return TypeAbonnementEntity(
      id: json['id'] ?? '',
      libelle: json['libelle'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'libelle': libelle,
    };
  }

  factory TypeAbonnementEntity.fromMap(Map<String, dynamic> map) {
    return TypeAbonnementEntity(
      id: map['id'] ?? '',
      libelle: map['libelle'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'libelle': libelle,
    };
  }

  TypeAbonnementEntity toEntity() {
    return TypeAbonnementEntity(
      id: id,
      libelle: libelle,
    );
  }

  factory TypeAbonnementEntity.fromEntity(TypeAbonnementEntity entity) {
    return TypeAbonnementEntity (
      id: entity.id,
      libelle: entity.libelle,
    );
  }
}