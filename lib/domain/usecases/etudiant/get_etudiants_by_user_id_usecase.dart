import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class GetEtudiantsByUserIdUsecase {
  final FirebaseRepository firebaseRepository;

  GetEtudiantsByUserIdUsecase({required this.firebaseRepository});

  Future<List<EtudiantEntity>> call(String userId) {
    return firebaseRepository.getEtudiantsByUserId(userId);
  }
}
