/* import 'package:flutter/material.dart'; */
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gestion_archive/core/errors.dart';
/* import 'package:flutter_local_notifications/flutter_local_notifications.dart'; */
import 'package:shared_preferences/shared_preferences.dart';

class DateUtils {
  static String formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  static String formatDateTime(DateTime date) {
    return "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}";
  }

  static bool isExpired(DateTime endDate) {
    return DateTime.now().isAfter(endDate);
  }
}

enum SuscriptionStatus { active, expired, cancelled, pending }

class SubscriptionUtils {
  static String getSubscriptionStatusText(SuscriptionStatus status) {
    switch (status) {
      case SuscriptionStatus.active:
        return "Actif";
      // ignore: unreachable_switch_case
      case SuscriptionStatus.active:
        return "Expiré";
      // ignore: unreachable_switch_case
      case SuscriptionStatus.active:
        return "Annulé";
      // ignore: unreachable_switch_case
      case SuscriptionStatus.active:
        return "En attente";
      default:
        return "Inconnu";
    }
  }
}

// Fonction pour valider un email
class Validator {

  static bool isValidPhoneNumber(String phone) {
    final RegExp regex = RegExp(r'^\+?[0-9]{10,14}$');
    return regex.hasMatch(phone);
  }
}



(bool, String?) validateEmail(String email, {bool setError = false, Function(bool)? onError}) {
  if (email.isEmpty) {
    if (setError && onError != null) onError(true);
    return (false, "Veuillez entrer votre email.");
  }
  if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email)) {
    if (setError && onError != null) onError(true);
    return (false, "Email invalide.");
  }
  if (setError && onError != null) onError(false);
  return (true, null);
}

(bool, String?) validateTextField(String text, String fieldName, {bool setError = false, Function(bool)? onError}) {
  if (text.isEmpty) {
    if (setError && onError != null) onError(true);
    return (false, "Veuillez entrer votre $fieldName.");
  }
  if (setError && onError != null) onError(false);
  return (true, null);
}


(bool, String?) validatePassword(String password) {
  if (password.isEmpty) {
    return (false, "Veuillez entrer votre mot de passe.");
  }

  if (password.length <= 8) {
    return (false, "Le mot de passe doit contenir plus de 8 caractères");
  }

  if (!RegExp(r'[A-Z]').hasMatch(password)) {
    return (false, "Le mot de passe doit contenir au moins une lettre majuscule");
  }

  if (!RegExp(r'[0-9]').hasMatch(password)) {
    return (false, "Le mot de passe doit contenir au moins un chiffre");
  }

  if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
    return (false, "Le mot de passe doit contenir au moins un caractère spécial");
  }

  return (true, null);
}


(bool, String?) validatePasswordMatch(
  String password,
  String confirmPassword, {
  bool setError = false,
  Function(bool)? onPasswordError,
  Function(bool)? onConfirmError,
}) {
  if (confirmPassword.isEmpty) {
    if (setError && onConfirmError != null) onConfirmError(true);
    return (false, "Veuillez confirmer votre mot de passe.");
  }
  if (password != confirmPassword) {
    if (setError) {
      if (onPasswordError != null) onPasswordError(true);
      if (onConfirmError != null) onConfirmError(true);
    }
    return (false, "Les mots de passe ne correspondent pas.");
  }
  if (setError) {
    if (onPasswordError != null) onPasswordError(false);
    if (onConfirmError != null) onConfirmError(false);
  }
  return (true, null);
}


(bool, String?) validateRole(int? roleId, {bool setError = false, Function(bool)? onError}) {
  if (roleId == null) {
    if (setError && onError != null) onError(true);
    return (false, "Veuillez sélectionner un rôle.");
  }
  if (setError && onError != null) onError(false);
  return (true, null);
}


(bool, String?) validateCheckbox(bool isChecked, {bool setError = false, Function(bool)? onError}) {
  if (!isChecked) {
    if (setError && onError != null) onError(true);
    return (false, "Vous devez accepter les conditions générales.");
  }
  if (setError && onError != null) onError(false);
  return (true, null);
}


AppException handleFirebaseAuthError(dynamic error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'user-not-found':
        return AppException(message: "Utilisateur non trouvé. Veuillez vérifier votre email.");
      case 'wrong-password':
        return AppException(message: "Mot de passe incorrect. Veuillez réessayer.");
      case 'account-exists-with-different-credential':
        return AppException(message: "Ce compte est déjà associé à une autre méthode de connexion. Essayez une autre méthode.");
      case 'invalid-credential':
        return AppException(message: "Erreur d'authentification Google. Veuillez vérifier votre connexion ou réessayer plus tard.");
      case 'operation-not-allowed':
        return AppException(message: "La connexion avec Google n'est pas autorisée. Contactez l'administrateur.");
      case 'user-disabled':
        return AppException(message: "Cet utilisateur a été désactivé. Contactez le support.");
      case 'popup-closed-by-user':
        return AppException(message: "La fenêtre de connexion Google a été fermée. Veuillez réessayer.");
      case 'network-request-failed':
        return AppException(message: "Erreur réseau. Vérifiez votre connexion Internet et réessayez.");
      default:
        return AppException(message: error.message ?? "Erreur inconnue lors de la connexion. Veuillez réessayer.");
    }
  } else if (error is AppException) {
    return error;
  }
  return AppException(message: "Erreur inattendue lors de la connexion : ${error.toString()}");
}

class StatefulWrapper extends StatefulWidget {
  final VoidCallback onInit;
  final Widget child;

  const StatefulWrapper({required this.onInit, required this.child, super.key});

  @override
  _StatefulWrapperState createState() => _StatefulWrapperState();
}

class _StatefulWrapperState extends State<StatefulWrapper> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}




class PreferencesUtils {
  static Future<void> saveUserRole(String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_role', role);
  }

  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role');
  }

  static Future<void> clearPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}

class AppMessages {
  static const String subscriptionSuccess =
      "Votre abonnement a été activé avec succès.";
  static const String subscriptionCancelled =
      "Votre abonnement a été annulé.";
  static const String paymentError =
      "Une erreur est servenue lors du paiment.";
}
