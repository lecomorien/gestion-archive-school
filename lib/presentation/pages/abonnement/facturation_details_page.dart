import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class FacturationDetailsPage extends StatefulWidget {
  final String uid;
  const FacturationDetailsPage({super.key, required this.uid});

  @override
  State<FacturationDetailsPage> createState() => _FacturationDetailsPageState();
}

class _FacturationDetailsPageState extends State<FacturationDetailsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('fr_FR', null).then((_) {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back, color: AppColors.backgroundColor),
        ),
        title: Text(
          "Détails de facturation",
          style: TextStyle(fontSize: 22, color: AppColors.backgroundColor),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
      ),
      backgroundColor: Colors.blue,
      body: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        margin: const EdgeInsets.only(top: 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: StreamBuilder<QuerySnapshot>(
          stream: _firestore
              .collection('factures')
              .where('userId', isEqualTo: widget.uid)
              .orderBy('date', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Erreur : ${snapshot.error.toString().contains("FAILED_PRECONDITION") ? "Un index est requis. Créez-le ici : https://console.firebase.google.com/v1/r/project/schoollife-track/firestore/indexes?create_composite=ClFwcm9qZWN0cy9zY2hvb2xsaWZlLXRyYWNrL2RhdGFiYXNlcy8oZGVmYXVsdCkvY29sbGVjdGlvbkdyb3Vwcy9mYWN0dXJlcy9pbmRleGVzL18QARoKCgZ1c2VySWQQARoICgRkYXRlEAIaDAoIX19uYW1lX18QAg" : snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text('Aucune facture trouvée.'));
            }

            final factures = snapshot.data!.docs;
            return ListView.builder(
              itemCount: factures.length,
              itemBuilder: (context, index) {
                final facture = factures[index].data() as Map<String, dynamic>;
                DateTime date;
                if (facture['date'] is Timestamp) {
                  date = (facture['date'] as Timestamp).toDate();
                } else if (facture['date'] is String) {
                  date = DateTime.parse(facture['date'] as String);
                } else {
                  date = DateTime.now();
                }
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: const Icon(Icons.receipt, color: Colors.green),
                    title: Text(
                      'Facture du ${DateFormat('d MMMM yyyy', 'fr_FR').format(date).replaceFirst('1', '1')}',
                    ),
                    subtitle: Text(
                      'Montant : ${facture['montant'] ?? 0} ${facture['currency'] ?? 'EUR'} - Statut : ${facture['status'] ?? 'En attente'}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}