import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class DeleteUserUsecase {
  final FirebaseRepository firebaseRepository;

  DeleteUserUsecase({required this.firebaseRepository});

  Future<void> call(String uid) {
    return firebaseRepository.deleteUser(uid);
  }
}