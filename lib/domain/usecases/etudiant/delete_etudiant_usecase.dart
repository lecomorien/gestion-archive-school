import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class DeleteEtudiantUsecase {
  final FirebaseRepository firebaseRepository;

  DeleteEtudiantUsecase({required this.firebaseRepository});

  Future<void> call(String etudiantId) {
    return firebaseRepository.deleteEtudiant(etudiantId);
  }
}
