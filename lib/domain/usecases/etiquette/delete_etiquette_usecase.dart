import 'package:gestion_archive/domain/repositories/etiquette_repository.dart';

class DeleteEtiquetteUsecase {
  final EtiquetteRepository etiquetteRepository;

  DeleteEtiquetteUsecase({required this.etiquetteRepository});
  
  Future<void> call(String etiquetteId) {
    return etiquetteRepository.deleteEtiquette(etiquetteId);
  }
}