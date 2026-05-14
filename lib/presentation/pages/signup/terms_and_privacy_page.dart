import 'package:flutter/material.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/presentation/utils/const.dart';

class TermsAndPrivacyPage extends StatefulWidget {
  final Function(bool) onDecisionMade;
  const TermsAndPrivacyPage({super.key, required this.onDecisionMade});

  @override
  State<TermsAndPrivacyPage> createState() => _TermsAndPrivacyPageState();
}

class _TermsAndPrivacyPageState extends State<TermsAndPrivacyPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isScrolledToEnd = false;
  bool _isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 50) {
      setState(() {
        _isScrolledToEnd = true;
        _isButtonEnabled = true;
      });
    } else {
      setState(() {
        _isScrolledToEnd = false;
        _isButtonEnabled = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Conditions & Confidentialité"),
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Conditions Générales d'Utilisation",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Bienvenue dans l'application ${AppConst.AppName}, conçue pour vous aider à gérer vos archives numériques de manière sécurisée et efficace. En utilisant cette application, vous acceptez les conditions suivantes :\n\n"
              "1. **Utilisation Légale** : Vous vous engagez à utiliser l'application uniquement à des fins légales et conformes aux lois en vigueur.\n"
              "2. **Données Personnelles** : Vos données sont stockées et protégées conformément à notre politique de confidentialité. Vous consentez à la collecte et au traitement de vos données pour les besoins de l'application.\n"
              "3. **Responsabilité** : L'application n'est pas responsable des pertes de données dues à une mauvaise utilisation ou à un manque de sauvegarde de votre part.\n"
              "4. **Mises à Jour** : Nous pouvons mettre à jour ces conditions à tout moment. Vous serez informé des changements via l'application.\n\n"
              "Pour toute question, contactez notre support à support@gestionarchive.com.",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            const Text(
              "Politique de Confidentialité",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Nous, chez ${AppConst.AppName}, accordons une grande importance à la protection de vos données personnelles. Voici notre engagement :\n\n"
              "1. **Collecte de Données** : Nous collectons uniquement les données nécessaires à la fourniture du service (email, nom, prénom, rôle).\n"
              "2. **Utilisation des Données** : Vos données sont utilisées pour la gestion de votre compte et l'amélioration de l'application. Elles ne seront pas vendues à des tiers.\n"
              "3. **Sécurité** : Vos données sont stockées sur des serveurs sécurisés et chiffrées.\n"
              "4. **Droits des Utilisateurs** : Vous pouvez demander l'accès, la modification ou la suppression de vos données en contactant support@gestionarchive.com.\n\n"
              "Dernière mise à jour : 05/06/2025.",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        color: AppColors.primaryColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(
              onPressed: _isButtonEnabled
                  ? () {
                      widget.onDecisionMade(true);
                      Navigator.pop(context, true);
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.textGreen,
                disabledBackgroundColor: Colors.grey,
              ),
              child: const Text("OK"),
            ),
            ElevatedButton(
              onPressed: () {
                widget.onDecisionMade(false);
                Navigator.pop(context, false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.textRed,
              ),
              child: const Text("Annuler"),
            ),
          ],
        ),
      ),
    );
  }
}