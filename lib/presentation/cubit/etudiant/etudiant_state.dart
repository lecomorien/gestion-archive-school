part of 'etudiant_cubit.dart';

abstract class EtudiantState extends Equatable {
  const EtudiantState();
}

class EtudiantInitial extends EtudiantState {
  @override
  List<Object> get props => [];
}

class EtudiantLoading extends EtudiantState {
  @override
  List<Object> get props => [];
}

class EtudiantSuccess extends EtudiantState {
  @override
  List<Object> get props => [];
}

class EtudiantLoaded extends EtudiantState {
  final List<EtudiantEntity> etudiants;

  const EtudiantLoaded(this.etudiants);

  @override
  List<Object?> get props => [etudiants];
}

class EtudiantFailure extends EtudiantState {
  final String? error;

  const EtudiantFailure({this.error});

  @override
  List<Object?> get props => [error];
}

class EtudiantDeleted extends EtudiantState {
  final String etudiantId;

  const EtudiantDeleted(this.etudiantId);
  @override
  List<Object?> get props => [etudiantId];
}

class EtudiantUpdated extends EtudiantState {
  final EtudiantEntity etudiant;

  const EtudiantUpdated(this.etudiant);

  @override
  List<Object?> get props => [etudiant];
}
