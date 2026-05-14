import 'package:equatable/equatable.dart';

class AbonnementEntity extends Equatable {
  final String id;
  final String typeAbonnementId;
  final String dateDebut;
  final String dateFin;
  final double montant;
  final String status;
  final String userId;
  final String offreId;
  final String? subscriptionId;
  final String createdAt;
  final bool isTrial;
  final String? trialStart;
  final String? trialEnd;

  const AbonnementEntity({
    required this.id,
    required this.typeAbonnementId,
    required this.dateDebut,
    required this.dateFin,
    required this.montant,
    required this.status,
    required this.userId,
    required this.offreId,
    required this.subscriptionId,
    required this.createdAt,
    this.isTrial = true,
    required this.trialStart,
    required this.trialEnd,
  });

  AbonnementEntity copyWith({
    String? id,
    String? typeAbonnementId,
    String? dateDebut,
    String? dateFin,
    double? montant,
    String? status,
    String? userId,
    String? offreId,
    String? subscriptionId,
    String? createdAt,
    bool? isTrial,
    String? trialStart,
    String? trialEnd,
  }) {
    return AbonnementEntity(
      id: id ?? this.id,
      typeAbonnementId: typeAbonnementId ?? this.typeAbonnementId,
      dateDebut: dateDebut ?? this.dateDebut,
      dateFin: dateFin ?? this.dateFin,
      montant: montant ?? this.montant,
      status: status ?? this.status,
      userId: userId ?? this.userId,
      offreId: offreId ?? this.offreId,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      createdAt: createdAt ?? this.createdAt,
      isTrial: isTrial ?? this.isTrial,
      trialStart: trialStart ?? this.trialStart,
      trialEnd: trialEnd ?? this.trialEnd,
    );
  }

  factory AbonnementEntity.fromJson(Map<String, dynamic> json) {
    return AbonnementEntity(
      id: json['id']?.toString() ?? '',
      typeAbonnementId: json['typeAbonnementId'] ?? '',
      dateDebut: json['dateDebut'] ?? '',
      dateFin: json['dateFin'] ?? '',
      montant: (json['montant'] ?? 0).toDouble(),
      status: json['status'] ?? '',
      userId: json['userId'] ?? '',
      offreId: json['offreId'] ?? '',
      subscriptionId: json['subscriptionId'] ?? '',
      createdAt: json['createdAt'] ?? '',
      isTrial: json['isTrial'] ?? false,
      trialStart: json['trialStart'],
      trialEnd: json['trialEnd'],
    );
  }

  @override
  List<Object?> get props => [
        id,
        typeAbonnementId,
        dateDebut,
        dateFin,
        montant,
        status,
        userId,
        offreId,
        subscriptionId,
        createdAt,
        isTrial,
        trialStart,
        trialEnd,
      ];
}
