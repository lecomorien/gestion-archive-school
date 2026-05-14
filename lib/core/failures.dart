abstract class Failure {
  final String message;

  const Failure({this.message = 'Une erreur est survenue'});
}

class ServerFailure extends Failure {
  const ServerFailure({String message = 'Erreur serveur'})
      : super(message: message);
}