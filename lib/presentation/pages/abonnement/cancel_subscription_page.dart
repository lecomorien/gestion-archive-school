import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/presentation/cubit/credential/credential_cubit.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';

class CancelSubscriptionPage extends StatelessWidget {
  final String uid;

  const CancelSubscriptionPage({super.key, required this.uid});

  /* Future<void> _cancelSubscription(BuildContext context) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Center(child: const Text("Confirmer la résiliation")),
        content: Center(child: const Text("Êtes-vous sûr de vouloir résilier votre abonnement ? Vous perdrez les avantages associés.")),
        actions: [
          Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MyButton(
                  widthValue: 120,
                  heightValue: 25,
                  text: "Annuler",
                  textColor: Colors.blue,
                  onPressed: () => Navigator.pop(context, false),
                  borderColor: Colors.blue,
                ),
                MyButton(
                  widthValue: 120,
                  heightValue: 25,
                  text: "Résilier",
                  textColor: Colors.red,
                  onPressed: () => Navigator.pop(context, true),
                  borderColor: Colors.red,
                ),
              ],
            ),
        ],
      ),
    );

    if (shouldCancel == true) {
      await context.read<CredentialCubit>().cancelSubscription(uid);
    }
  } */

 Future<void> _cancelSubscription(BuildContext context) async {
  final shouldCancel = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Center(child: Text("Confirmer la résiliation")),
      content: SizedBox(
        height: 100,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              "Êtes-vous sûr de vouloir résilier votre abonnement ?",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            SizedBox(height: 10),
            Text(
              "Vous perdrez les avantages associés.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      backgroundColor: Colors.white,
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            MyButton(
              widthValue: 100,
              heightValue: 35,
              text: "Annuler",
              textColor: Colors.blue,
              onPressed: () => Navigator.pop(context, false),
              borderColor: Colors.blue,
            ),
            MyButton(
              widthValue: 100,
              heightValue: 35,
              text: "Résilier",
              textColor: Colors.red,
              onPressed: () => Navigator.pop(context, true),
              borderColor: Colors.red,
            ),
          ],
        ),
      ],
    ),
  );

  if (shouldCancel == true) {
    await context.read<CredentialCubit>().cancelSubscription(uid);
  }
}

  @override
  Widget build(BuildContext context) {
    return BlocListener<CredentialCubit, CredentialState>(
      listener: (context, state) {
        if (state is CredentialLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.blue)),
          );
        } else if (state is CredentialSuccess) {
          Navigator.pop(context);
          Fluttertoast.showToast(
            msg: "Abonnement résilié avec succès !",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.CENTER,
            backgroundColor: Colors.green,
            textColor: Colors.white,
            fontSize: 16.0,
          );
          Navigator.pop(context);
        } else if (state is CredentialFailure) {
          Navigator.pop(context);
          Fluttertoast.showToast(
            msg: state.error!,
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.CENTER,
            backgroundColor: Colors.red,
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.blue,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: AppColors.backgroundColor),
          ),
          title: Text(
            "Résilier l'abonnement",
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
                  'Résilier votre abonnement',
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
                          'ATTENTION',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.red),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "La résiliation de votre abonnement prendra effet immédiatement. Vous perdrez tous les avantages associés, et vous ne serez plus facturé.",
                          style: TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 24),
                        Center(
                          child: ElevatedButton(
                            onPressed: () => _cancelSubscription(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              "Résilier l'abonnement",
                              style: TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          ),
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
                          'BESOIN D’AIDE ?',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 12),
                        ListTile(
                          leading: const Icon(Icons.support, color: Colors.blue),
                          title: const Text("Contacter le support"),
                          onTap: () {
                            Fluttertoast.showToast(
                              msg: "Support contacté",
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}