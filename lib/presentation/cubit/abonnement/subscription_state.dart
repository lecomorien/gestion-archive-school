part of 'subscription_cubit.dart';

abstract class SubscriptionState extends Equatable {
  const SubscriptionState();
  @override
  List<Object> get props => [];
}

class SubscriptionInitial extends SubscriptionState {
  @override
  List<Object> get props => [];
}

class SubscriptionLoading extends SubscriptionState {
  @override
  List<Object> get props => [];
}

class SubscriptionSuccess extends SubscriptionState {
  final String sessionId;
  const SubscriptionSuccess({required this.sessionId});
}

class SubscriptionFailure extends SubscriptionState {
  final String error;
  const SubscriptionFailure({required this.error});

  @override
  List<Object> get props => [error];
}
