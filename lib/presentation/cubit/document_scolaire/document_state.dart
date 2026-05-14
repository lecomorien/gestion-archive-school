part of 'document_cubit.dart';

abstract class DocumentState extends Equatable {
  const DocumentState();
}

class DocumentInitial extends DocumentState {
  @override
  List<Object> get props => [];
}

class DocumentLoading extends DocumentState {
  @override
  List<Object> get props => [];
}

class DocumentSuccess extends DocumentState {
  final String message;
  const DocumentSuccess(this.message);

  @override
  List<Object> get props => [message];
}

class DocumentLoaded extends DocumentState {
  final List<DocumentEntity> documents;
  const DocumentLoaded(this.documents);

  @override
  List<Object?> get props => [documents];
}

class DocumentFailure extends DocumentState {
  final String? error;
  const DocumentFailure({this.error});

  @override
  List<Object?> get props => [error];
}

class DocumentUpdated extends DocumentState {
  final DocumentEntity document;
  const DocumentUpdated(this.document);

  @override
  List<Object?> get props => [document];
}

class DocumentDeleted extends DocumentState {
  final String idDoc;
  const DocumentDeleted(this.idDoc);

  @override
  List<Object?> get props => [idDoc];
}