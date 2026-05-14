import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/domain/repositories/firebase_repository.dart';

class CompleteProfileUsecase {
  final FirebaseRepository repository;

  CompleteProfileUsecase({required this.repository});

  Future<void> call(UserEntity user)async{
    return repository.completeProfile(user);
  }

}