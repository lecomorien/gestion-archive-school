import 'package:dartz/dartz.dart';
import 'package:gestion_archive/core/errors.dart';
import 'package:gestion_archive/data/remote_data_source/firebase_remote_data_source.dart';
import 'package:gestion_archive/domain/repositories/subscription_repository.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final FirebaseRemoteDataSource remoteDataSource;

  SubscriptionRepositoryImpl({required this.remoteDataSource});
  
  @override
  Future<void> cancelSubscription(String uid) async =>
      remoteDataSource.cancelSubscription(uid);

}