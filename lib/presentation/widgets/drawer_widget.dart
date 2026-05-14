import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/presentation/cubit/user/user_cubit.dart';
import 'package:gestion_archive/presentation/pages/abonnement/abonnement_page.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/pages/profil/accueil_page.dart';
import 'package:gestion_archive/presentation/pages/comptes_enfants/Depuis_dashboard/manuelement/liste_enfant_page.dart';
import 'package:gestion_archive/presentation/widgets/drawer_header_widget.dart';

class CustomDrawerWidget extends StatefulWidget {
  final String uid;

  const CustomDrawerWidget({super.key, required this.uid});

  @override
  State<CustomDrawerWidget> createState() => _CustomDrawerWidgetState();
}

class _CustomDrawerWidgetState extends State<CustomDrawerWidget> {
  Future<void> _submitLogOut() async {
    BlocProvider.of<AuthCubit>(context).loggedOut();
    print("deconnexion");
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: FutureBuilder<UserEntity?>(
        future: BlocProvider.of<UserCubit>(context).getUserById(widget.uid),
        builder: (context, snapshot) {
          /* if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } */

          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text("Erreur lors du chargement de l'utilisateur"),
            );
          }

          final user = snapshot.data!;
          final displayName =
              "${user.firstName ?? 'Prénom'} ${user.lastName ?? 'Nom'}";
          final displayEmail = user.email ?? "email@example.com";

          return Column(
            children: [
              DrawerHeaderWidget(
                displayName: displayName,
                displayEmail: displayEmail,
                photoUrl: user.photo,
              ),
              SizedBox(height: 5),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  vertical: -10.0,
                  horizontal: 16.0,
                ),
                leading: const Icon(Icons.person, color: Colors.grey),
                title: const Text('Profil'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AccueilPage(uid: widget.uid),
                    ),
                  );
                },
              ),
              Divider(thickness: 1, color: Colors.black),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  vertical: -10.0,
                  horizontal: 16.0,
                ),
                leading: const Icon(Icons.subscriptions, color: Colors.grey),
                title: const Text('Abonnement'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AbonnementPage(uid: widget.uid),
                    ),
                  );
                },
              ),
              Divider(thickness: 1, color: Colors.black),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  vertical: -10.0,
                  horizontal: 16.0,
                ),
                leading: const Icon(Icons.group, color: Colors.grey),
                title: const Text('Mes enfants'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ListeEnfantPage(uid: widget.uid),
                    ),
                  );
                },
              ),
              const Spacer(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Déconnexion',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () async {
                  _submitLogOut();
                },
              ),
              SizedBox(height: 30),
            ],
          );
        },
      ),
    );
  }
}
