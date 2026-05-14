part of 'etiquette_cubit.dart';


abstract class EtiquetteState extends Equatable {
  const EtiquetteState();
}

class EtiquetteInitial extends EtiquetteState {
  @override
  List<Object> get props => [];
}

class EtiquetteLoading extends EtiquetteState {
  @override
  List<Object> get props => [];
}

class EtiquetteSuccess extends EtiquetteState {
  @override
  List<Object> get props => [];
}

class EtiquetteLoaded extends EtiquetteState {
  final List<EtiquetteEntity> etiquettes;

  const EtiquetteLoaded(this.etiquettes);

  @override
  List<Object?> get props => [etiquettes];
}

class EtiquetteFailure extends EtiquetteState {
  final String? error;

  const EtiquetteFailure({this.error});

  @override
  List<Object?> get props => [error];
}

class EtiquetteDeleted extends EtiquetteState {
  final String etiquetteId;

  const EtiquetteDeleted(this.etiquetteId);
  @override
  List<Object?> get props => [etiquetteId];
}

class EtiquetteUpdated extends EtiquetteState {
  final EtiquetteEntity etiquette;

  const EtiquetteUpdated(this.etiquette);

  @override
  List<Object?> get props => [etiquette];
}