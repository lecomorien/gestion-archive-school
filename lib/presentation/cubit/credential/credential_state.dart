part of 'credential_cubit.dart';

abstract class CredentialState extends Equatable {
  const CredentialState();
}

class CredentialInitial extends CredentialState {
  @override
  List<Object> get props => [];
}

class CredentialLoading extends CredentialState {
  @override
  List<Object> get props => [];
}

class CredentialSuccess extends CredentialState {
  final String? uid;
  final bool? hasStudents;

  const CredentialSuccess({this.uid, this.hasStudents});
  @override
  List<Object?> get props => [uid, hasStudents];
}

class CredentialSuccessUser extends CredentialState {
  final UserEntity user;
  const CredentialSuccessUser(this.user);
  @override
  List<Object> get props => [user];
}

class CredentialSuccessCode extends CredentialState {
  final String? code;
  const CredentialSuccessCode({required this.code});
  @override
  List<Object?> get props => [code];
}

class CredentialFailure extends CredentialState {
  final String? error;
  const CredentialFailure({required this.error});
  @override
  List<Object?> get props => [error];
}
