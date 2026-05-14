import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class GetCurrentUserIdUsecase {
  final FirebaseRepository firebaseRepository;
  
  GetCurrentUserIdUsecase({required this.firebaseRepository});
  
  Future<String> call() async{
    return await firebaseRepository.getCurrentUId();
  }
}
