import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/presentation/cubit/user/user_cubit.dart';
import 'package:gestion_archive/presentation/widgets/drawer_header_widget.dart';

class ComptesDrawer extends StatefulWidget {
  final String uid;

  const ComptesDrawer({super.key, required this.uid});

  @override
  State<ComptesDrawer> createState() => _ComptesDrawerState();
}

class _ComptesDrawerState extends State<ComptesDrawer> {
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
            return const Center(child: Text("Erreur lors du chargement de l'utilisateur"));
          }

          final user = snapshot.data!;
          final displayName = "${user.firstName ?? 'Prénom'} ${user.lastName ?? 'Nom'}";
          final displayEmail = user.email ?? "email@example.com";

          return Column(
            children: [
              DrawerHeaderWidget(
                displayName: displayName,
                displayEmail: displayEmail,
                photoUrl: user.photo,
              ),
              const Spacer(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Déconnexion',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  BlocProvider.of<AuthCubit>(context).loggedOut();
                },
              ),
            ],
          );
        },
      ),
    );
  }
}