

part of 'offre_cubit.dart';

abstract class OffreState extends Equatable {
  const OffreState();
}

class OffreInitial extends OffreState {
  @override
  List<Object?> get props => [];
}

class OffreLoading extends OffreState {
  @override
  List<Object?> get props => [];
}

class OffreLoaded extends OffreState {
  final List<OffreEntity> offres;
  const OffreLoaded({required this.offres});
  @override
  List<Object?> get props => [offres];
}

class OffreError extends OffreState {
  final String message;
  const OffreError({required this.message});
  @override
  List<Object?> get props => [message];
}
