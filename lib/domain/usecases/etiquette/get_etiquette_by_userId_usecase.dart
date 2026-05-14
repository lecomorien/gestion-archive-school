import 'package:gestion_archive/domain/entities/etiquette_entity.dart';
import 'package:gestion_archive/domain/repositories/etiquette_repository.dart';

class GetEtiquettesByUserIdUsecase{
  final EtiquetteRepository etiquetteRepository;

  GetEtiquettesByUserIdUsecase({required this.etiquetteRepository});
  
  Future<List<EtiquetteEntity>> call(String userId) {
    return etiquetteRepository.getEtiquettesByUserId(userId);
  }
}