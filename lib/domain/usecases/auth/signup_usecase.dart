import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class SignupUseCase {
  final FirebaseRepository firebaseRepository;

  SignupUseCase({required this.firebaseRepository});

  Future<void> signUp(UserEntity user) {
    return firebaseRepository.signUp(user);
  }
}
