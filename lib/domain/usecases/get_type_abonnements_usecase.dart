import 'package:gestion_archive/domain/entities/type_abonnement_entity.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class GetTypeAbonnementsUsecase {
  final FirebaseRepository firebaseRepository;
  GetTypeAbonnementsUsecase({required this.firebaseRepository});
  Future<List<TypeAbonnementEntity>> call() async {
    return await firebaseRepository.getAllTypeAbonnements();
  }
}
