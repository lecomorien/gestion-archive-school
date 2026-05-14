import 'package:equatable/equatable.dart';

class FactureEntity extends Equatable {
  final String? id;
  final String? abonnementId;
  final String? subscriptionId; // Stripe
  final String? userId;
  final String? offreId;
  final double? montant;
  final String? typeAbonnement; // pour affichage rapide
  final String? status; // payée, échouée
  final String? date;

  FactureEntity({
    required this.id,
    required this.abonnementId,
    required this.subscriptionId,
    required this.userId,
    required this.offreId,
    required this.montant,
    required this.typeAbonnement,
    required this.status,
    required this.date,
  });

  FactureEntity copyWith({
    String? id,
    String? abonnementId,
    String? subscriptionId,
    String? userId,
    String? offreId,
    double? montant,
    String? typeAbonnement,
    String? status,
    String? date,
  }) {
    return FactureEntity(
      id: id ?? this.id,
      abonnementId: abonnementId ?? this.abonnementId,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      userId: userId ?? this.userId,
      offreId: offreId ?? this.offreId,
      montant: montant ?? this.montant,
      typeAbonnement: typeAbonnement ?? this.typeAbonnement,
      status: status ?? this.status,
      date: date ?? this.date,
    );
  }

  factory FactureEntity.fromJson(Map<String, dynamic> json) {
    return FactureEntity(
      id: json['id']?.toString() ?? '',
      abonnementId: json['abonnementId'] ?? '',
      subscriptionId: json['subscriptionId'] ?? '',
      userId: json['userId'] ?? '',
      offreId: json['offreId'] ?? '',
      montant: (json['montant'] ?? 0).toDouble(),
      typeAbonnement: json['typeAbonnement'],
      status: json['status'] ?? '',
      date: json['date'] ?? '',
    );
  }

  
  @override
  // TODO: implement props
  List<Object?> get props => [
    id,
    abonnementId,
    subscriptionId,
    userId,
    offreId,
    montant,
    typeAbonnement,
    status,
    date,
  ];

}
