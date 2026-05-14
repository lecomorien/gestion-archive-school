

part of 'role_cubit.dart';

abstract class RoleState extends Equatable {
  const RoleState();
}

class RoleInitial extends RoleState {
  @override
  List<Object?> get props => [];
}

class RoleLoading extends RoleState {
  @override
  List<Object?> get props => [];
}

class RoleLoaded extends RoleState {
  final List<Role> roles;
  const RoleLoaded({required this.roles});
  @override
  List<Object?> get props => [roles];
}

class RoleError extends RoleState {
  final String message;
  const RoleError({required this.message});
  @override
  List<Object?> get props => [message];
}
