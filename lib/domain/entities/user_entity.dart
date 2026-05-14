import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String? id;
  final String? lastName;
  final String? firstName;
  final String? username;
  final String? birthDate;
  final String? phone;
  final String? email;
  final int? roleId;
  final String? password;
  final String? photo;
  final bool? isVerified;
  final String? stripeCustomerId;

  const UserEntity({
    this.id,
    this.lastName,
    this.firstName,
    this.username,
    this.birthDate,
    this.phone,
    this.email,
    this.roleId,
    this.password,
    this.photo,
    this.isVerified = false,
    this.stripeCustomerId,
  });

  UserEntity copyWith({
    String? id,
    String? lastName,
    String? firstName,
    String? username,
    String? birthDate,
    String? phone,
    String? email,
    String? password,
    int? roleId,
    String? photo,
    bool? isVerified,
    String? stripeCustomerId,
  }) {
    return UserEntity(
      id: id ?? this.id,
      lastName: lastName ?? this.lastName,
      firstName: firstName ?? this.firstName,
      username: username ?? this.username,
      birthDate: birthDate ?? this.birthDate,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      password: password ?? this.password,
      roleId: roleId ?? this.roleId,
      photo: photo ?? this.photo,
      isVerified: isVerified ?? this.isVerified,
      stripeCustomerId: stripeCustomerId ?? this.stripeCustomerId,
    );
  }

  @override
  List<Object?> get props => [
    id,
    lastName,
    firstName,
    username,
    birthDate,
    phone,
    email,
    roleId,
    password,
    photo,
    isVerified,
    stripeCustomerId,
  ];

  factory UserEntity.fromJson(Map<String, dynamic> json) {
    return UserEntity(
      id: json['id']?.toString(),
      lastName: json['lastName'],
      firstName: json['firstName'],
      username: json['username'],
      birthDate: json['birthDate'],
      phone: json['phone'],
      email: json['email'],
      roleId: json['roleId'],
      password: json['password'],
      photo: json['photo'],
      isVerified: json['isVerified'],
      stripeCustomerId: json['stripeCustomerId'],
    );
  }
}
