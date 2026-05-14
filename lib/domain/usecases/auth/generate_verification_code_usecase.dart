import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class GenerateVerificationCodeUsecase {
  final FirebaseRepository firebaseRepository;

  GenerateVerificationCodeUsecase({required this.firebaseRepository});

  Future<String> call(String email) async {
    return await firebaseRepository.generateVerificationCode(email);
  }
}
