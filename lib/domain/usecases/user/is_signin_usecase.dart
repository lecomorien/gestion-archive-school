import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class IsSigninUsecase {
  final FirebaseRepository firebaseRepository;

  IsSigninUsecase({required this.firebaseRepository});

  Future<bool> call() async{
    return firebaseRepository.isSignIn();
  }
}