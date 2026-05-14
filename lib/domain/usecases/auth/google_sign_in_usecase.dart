
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class GoogleSignInUseCase{
  final FirebaseRepository repository;

  GoogleSignInUseCase({required this.repository});

  Future<String> call(){
    return repository.googleAuth();
  }
}