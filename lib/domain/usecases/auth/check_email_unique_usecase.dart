import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class CheckEmailUniqueUseCase {
  final FirebaseRepository repository;

  CheckEmailUniqueUseCase({required this.repository});

  Future<bool> call(String email) async {
    return await repository.isEmailUnique(email);
  }
  
}