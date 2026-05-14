import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';

class DataPrivacySettingsPage extends StatefulWidget {
  final String uid;

  const DataPrivacySettingsPage({super.key, required this.uid});

  @override
  State<DataPrivacySettingsPage> createState() =>
      _DataPrivacySettingsPageState();
}

class _DataPrivacySettingsPageState extends State<DataPrivacySettingsPage> {
  bool _shareDataForAnalytics = true;
  bool _receiveMarketingEmails = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back, color: AppColors.backgroundColor),
        ),
        title: Text(
          "Paramètres de confidentialité",
          style: TextStyle(fontSize: 22, color: AppColors.backgroundColor),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        margin: const EdgeInsets.only(top: 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Confidentialité et données',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PRÉFÉRENCES',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        title: const Text(
                          "Partager mes données pour l'analyse",
                        ),
                        subtitle: const Text(
                          "Permet d'améliorer nos services",
                          style: TextStyle(fontSize: 12),
                        ),
                        value: _shareDataForAnalytics,
                        activeColor: Colors.blue,
                        onChanged: (value) {
                          setState(() {
                            _shareDataForAnalytics = value;
                          });
                          Fluttertoast.showToast(
                            msg: "Préférence mise à jour",
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.CENTER,
                            backgroundColor: Colors.green,
                            textColor: Colors.white,
                            fontSize: 16.0,
                          );
                        },
                      ),
                      SwitchListTile(
                        title: const Text("Recevoir des emails marketing"),
                        subtitle: const Text(
                          "Offres et promotions",
                          style: TextStyle(fontSize: 12),
                        ),
                        value: _receiveMarketingEmails,
                        activeColor: Colors.blue,
                        onChanged: (value) {
                          setState(() {
                            _receiveMarketingEmails = value;
                          });
                          Fluttertoast.showToast(
                            msg: "Préférence mise à jour",
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.CENTER,
                            backgroundColor: Colors.green,
                            textColor: Colors.white,
                            fontSize: 16.0,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ACTIONS SUR LES DONNÉES',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        leading: const Icon(Icons.download, color: Colors.blue),
                        title: const Text("Télécharger mes données"),
                        onTap: () {
                          Fluttertoast.showToast(
                            msg: "Téléchargement démarré",
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.CENTER,
                            backgroundColor: Colors.green,
                            textColor: Colors.white,
                            fontSize: 16.0,
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.delete, color: Colors.red),
                        title: const Text(
                          "Supprimer toutes mes données",
                          style: TextStyle(color: Colors.red),
                        ),
                        onTap: () async {
                          final shouldDelete = await showDialog<bool>(
                            context: context,
                            builder:
                                (context) => AlertDialog(
                                  title: Center(
                                    child: const Text("Suppression"),
                                  ),
                                  content: SizedBox(
                                    height: 100,
                                    child: Center(
                                      child: const Text(
                                        "Êtes-vous sûr de vouloir supprimer toutes vos données ? Cette action est irréversible.",
                                      ),
                                    ),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  backgroundColor: Colors.white,
                                  actions: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        MyButton(
                                          widthValue: 120,
                                          heightValue: 25,
                                          text: "Annuler",
                                          textColor: Colors.blue,
                                          onPressed:
                                              () =>
                                                  Navigator.pop(context, false),
                                          borderColor: Colors.blue,
                                        ),
                                        MyButton(
                                          widthValue: 120,
                                          heightValue: 25,
                                          text: "Supprimer",
                                          textColor: Colors.red,
                                          onPressed:
                                              () =>
                                                  Navigator.pop(context, true),
                                          borderColor: Colors.red,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                          );
                          if (shouldDelete == true) {
                            Fluttertoast.showToast(
                              msg: "Données supprimées avec succès",
                              toastLength: Toast.LENGTH_SHORT,
                              gravity: ToastGravity.CENTER,
                              backgroundColor: Colors.green,
                              textColor: Colors.white,
                              fontSize: 16.0,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
