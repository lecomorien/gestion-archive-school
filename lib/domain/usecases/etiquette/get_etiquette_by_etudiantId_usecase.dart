import 'package:gestion_archive/domain/entities/etiquette_entity.dart';
import 'package:gestion_archive/domain/repositories/etiquette_repository.dart';

class GetEtiquetteByEtudiantidUsecase{
  final EtiquetteRepository etiquetteRepository;

  GetEtiquetteByEtudiantidUsecase({required this.etiquetteRepository});
  
  Future<List<EtiquetteEntity>> call(String userId) {
    return etiquetteRepository.getEtiquettesByEtudiantId(userId);
  }
}