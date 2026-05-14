import 'package:gestion_archive/domain/entities/offre_entity.dart';

abstract class OffreRepository {
  Future<List<OffreEntity>> getOffres();
}