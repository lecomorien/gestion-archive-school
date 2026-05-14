import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class GetUserByIdUsecase {
  final FirebaseRepository firebaseRepository;

  GetUserByIdUsecase({required this.firebaseRepository});

  Future<UserEntity?> call(String uid) {
    return firebaseRepository.getUserById(uid);
  }
}
