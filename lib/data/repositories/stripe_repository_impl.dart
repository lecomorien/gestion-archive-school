import 'package:gestion_archive/data/services/stripe_service.dart';
import 'package:gestion_archive/domain/repositories/stripe_repository.dart';

class StripeRepositoryImpl implements StripeRepository {
  final StripeService stripeService;

  StripeRepositoryImpl({required this.stripeService});

  @override
  Future<String> createCheckoutSession(String userId, String offreId) async {
    return await stripeService.createCheckoutSession(userId, offreId);
  }
}