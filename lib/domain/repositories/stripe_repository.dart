abstract class StripeRepository {
  Future<String> createCheckoutSession(String userId, String offreId);
}