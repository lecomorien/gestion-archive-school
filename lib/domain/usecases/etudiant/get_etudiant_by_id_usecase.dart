import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class GetEtudiantByIdUsecase {
  final FirebaseRepository firebaseRepository;

  GetEtudiantByIdUsecase({required this.firebaseRepository});

  Future<EtudiantEntity?> call(String uid) {
    return firebaseRepository.getEtudiantById(uid);
  }
}
