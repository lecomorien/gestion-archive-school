import 'package:gestion_archive/domain/entities/offre_entity.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class GetOffresUsecase {
  final FirebaseRepository firebaseRepository;
  GetOffresUsecase({required this.firebaseRepository});
  Future<List<OffreEntity>> call() async {
    return await firebaseRepository.getOffres();
  }
}
