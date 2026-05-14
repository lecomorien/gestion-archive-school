
part of 'auth_cubit.dart';

abstract class AuthState extends Equatable {
  const AuthState();
}

class AuthInitial extends AuthState {
  @override
  List<Object?> get props => [];
}

class AuthenticatedState extends AuthState {
  final String uid;

  const AuthenticatedState({required this.uid});
  @override
  List<Object?> get props => [uid];
}

class UnAuthenticated extends AuthState {
  @override
  List<Object?> get props => [];
}

class ProfileCompletionRequiredState extends AuthState {
  final String uid;

  const ProfileCompletionRequiredState({required this.uid});

  @override
  List<Object?> get props => [uid];
}
