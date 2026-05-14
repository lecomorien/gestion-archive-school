import 'package:gestion_archive/domain/entities/etiquette_entity.dart';
import 'package:gestion_archive/domain/repositories/etiquette_repository.dart';

class GetEtiquettesByDateUsecase{
  final EtiquetteRepository etiquetteRepository;

  GetEtiquettesByDateUsecase({required this.etiquetteRepository});
  
  Future<List<EtiquetteEntity>> call(String date) {
    return etiquetteRepository.getEtiquettesByDate(date);
  }
}