import '../../../domain/entities/role.dart';

class RoleModel {
  final String id;
  final String label;

  RoleModel({required this.id, required this.label});

  factory RoleModel.fromMap(Map<String, dynamic> map) {
    return RoleModel(
      id: map['id'],
      label: map['label'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': label,
    };
  }

  Role toEntity() {
    return Role(
      id: id,
      label: label,
    );
  }

  factory RoleModel.fromEntity(Role role) {
    return RoleModel(
      id: role.id,
      label: role.label,
    );
  }
}
