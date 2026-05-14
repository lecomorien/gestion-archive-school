import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class CreateEtudiantUsecase {
  final FirebaseRepository firebaseRepository;

  CreateEtudiantUsecase({required this.firebaseRepository});

  Future<void> call(EtudiantEntity etudiant) {
    return firebaseRepository.createEtudiant(etudiant);
  }
}