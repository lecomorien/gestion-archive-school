import 'package:gestion_archive/domain/entities/etiquette_entity.dart';
import 'package:gestion_archive/domain/repositories/etiquette_repository.dart';

class GetEtiquettesByIdUsecase {
  final EtiquetteRepository etiquetteRepository;

  GetEtiquettesByIdUsecase({required this.etiquetteRepository});
  
  Future<List<EtiquetteEntity>> call(String etiquetteId) {
    return etiquetteRepository.getEtiquettesById(etiquetteId);
  }
}