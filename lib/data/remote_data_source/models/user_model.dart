import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    super.id,
    super.lastName,
    super.firstName,
    super.username,
    super.birthDate,
    super.phone,
    super.email,
    super.roleId,
    super.password,
    super.photo,
    super.isVerified,
    super.stripeCustomerId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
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
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lastName': lastName,
      'firstName': firstName,
      'username': username,
      'birthDate': birthDate,
      'phone': phone,
      'email': email,
      'roleId': roleId,
      'password': password,
      'photo': photo,
      'isVerified': isVerified,
      'stripeCustomerId': stripeCustomerId,
    };
  }

  factory UserModel.fromSnapshot(DocumentSnapshot snapshot) {
    return UserModel(
      id: snapshot.get('id'),
      lastName: snapshot.get('lastName'),
      firstName: snapshot.get('firstName'),
      username: snapshot.get('username'),
      birthDate: snapshot.get('birthDate'),
      phone: snapshot.get('phone'),
      email: snapshot.get('email'),
      roleId: snapshot.get('roleId'),
      password: snapshot.get('password'),
      photo: snapshot.get('photo'),
      isVerified: snapshot.get('isVerified'),
      stripeCustomerId: snapshot.get('stripeCustomerId'),
    );
  }

  Map<String, dynamic> toDocument() {
    return {
      'id': id,
      'lastName': lastName,
      'firstName': firstName,
      'username': username,
      'birthDate': birthDate,
      'phone': phone,
      'email': email,
      'roleId': roleId,
      'password': password,
      'photo': photo,
      'isVerified': isVerified ?? false,
      'stripeCustomerId': stripeCustomerId,
    };
  }
}
