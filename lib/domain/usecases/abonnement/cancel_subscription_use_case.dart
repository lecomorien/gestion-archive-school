
import 'package:gestion_archive/domain/repositories/subscription_repository.dart';

class CancelSubscriptionUseCase {
  final SubscriptionRepository subscriptionRepository;

  CancelSubscriptionUseCase({required this.subscriptionRepository});

  Future<void> call(String uid) {
    return subscriptionRepository.cancelSubscription(uid);
  }
}