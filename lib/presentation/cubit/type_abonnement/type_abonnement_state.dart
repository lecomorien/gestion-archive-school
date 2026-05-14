part of 'type_abonnement_cubit.dart';

abstract class TypeAbonnementState extends Equatable {
  const TypeAbonnementState();
}

class TypeAbonnementInitial extends TypeAbonnementState {
  @override
  List<Object?> get props => [];
}

class TypeAbonnementLoading extends TypeAbonnementState {
  @override
  List<Object?> get props => [];
}

class TypeAbonnementLoaded extends TypeAbonnementState {
  final List<TypeAbonnementEntity> types;
  const TypeAbonnementLoaded({required this.types});
  @override
  List<Object?> get props => [types];
}

class TypeAbonnementError extends TypeAbonnementState {
  final String message;
  const TypeAbonnementError({required this.message});
  @override
  List<Object?> get props => [message];
}