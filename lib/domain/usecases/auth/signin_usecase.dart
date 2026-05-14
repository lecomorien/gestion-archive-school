import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class SigninUsecase {
  final FirebaseRepository firebaseRepository;

  SigninUsecase({required this.firebaseRepository});

  Future<void> call(UserEntity user) {
    return firebaseRepository.signIn(user);
  }
}
