import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class UpdateEtudiantUsecase {
  final FirebaseRepository firebaseRepository;

  UpdateEtudiantUsecase({required this.firebaseRepository});

  Future<void> call(EtudiantEntity etudiant) {
    return firebaseRepository.updateEtudiant(etudiant);
  }
}
