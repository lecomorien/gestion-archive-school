import 'package:gestion_archive/domain/entities/etiquette_entity.dart';
import 'package:gestion_archive/domain/repositories/etiquette_repository.dart';

class CreateEtiquetteUsecase {
  final EtiquetteRepository etiquetteRepository;

  CreateEtiquetteUsecase({required this.etiquetteRepository});
  
  Future<void> call(EtiquetteEntity etiquette) {
    return etiquetteRepository.createEtiquette(etiquette);
  }
}
