import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

abstract class AppError implements Exception {
  final String message;
  AppError(this.message);

  @override
  String toString() => message;
}

class AuthError extends AppError {
  AuthError(String message) : super("Erreur d'authentification: $message");
}

class PaymentError extends AppError {
  PaymentError(String message) : super("Erreur de paiement: $message");
}

class SubscriptionError extends AppError {
  SubscriptionError(String message) : super("Erreur d'abonnement: $message");
}

class ValidationError extends AppError {
  ValidationError(String message) : super("Erreur de validation: $message");
}

class ErrorMessages {
  static const String invalidEmail = "L'adresse e-mail est invalide.";
  static const String weakPassword = "Le mot de passe est trop faible.";
  static const String userNotFound = "Utilisateur non trouvé.";
  static const String incorrectPassword = "Mot de passe incorrect.";
  static const String subscriptionExpired = "Votre abonnement a expiré.";
  static const String paymentFailed =
      "Le paiement a échoué. Vérifiez votre carte.";
  static const String networdIssue =
      "Problème de connexion. vérifiez votre réseau.";
  static const String champs = "Le champs est obligatoire.";
}


void showErrorToast(String message) {
  Fluttertoast.showToast(
    msg: message,
    toastLength: Toast.LENGTH_LONG,
    gravity: ToastGravity.CENTER,
    timeInSecForIosWeb: 3,
    backgroundColor: Colors.red,
    textColor: Colors.white,
    fontSize: 16.0,
  );
}

// Fonction pour afficher un message d'erreur avec SnackBar
void showErrorSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: TextStyle(color: Colors.white, fontSize: 16.0),
      ),
      backgroundColor: Colors.red,
      duration: Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
    ),
  );
}

class AppException implements Exception {
  final String message;

  AppException({required this.message});

  @override
  String toString() => message;
}