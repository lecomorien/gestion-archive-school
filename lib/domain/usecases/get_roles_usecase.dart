import 'package:gestion_archive/domain/entities/role.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class GetRolesUsecase {
  final FirebaseRepository firebaseRepository;
  GetRolesUsecase({required this.firebaseRepository});
  Future<List<Role>> call() async {
    return await firebaseRepository.getRoles();
  }
}
