import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
import 'package:gestion_archive/presentation/cubit/user/user_cubit.dart';
import 'package:gestion_archive/presentation/pages/comptes_enfants/Depuis_dashboard/manuelement/detail_etudiant_page.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/drawer_widget.dart';

class ListePage extends StatefulWidget {
  final String uid;
  const ListePage({super.key, required this.uid});

  @override
  State<ListePage> createState() => _ListePageState();
}

class _ListePageState extends State<ListePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  List<EtudiantEntity> _allEtudiants = [];
  List<EtudiantEntity> _filteredEtudiants = [];

  @override
  void initState() {
    super.initState();
    context.read<EtudiantCubit>().getEtudiants(widget.uid);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  String _capitalizeFirstName(String firstName) {
    if (firstName.isEmpty) return firstName;
    return firstName[0].toUpperCase() + firstName.substring(1).toLowerCase();
  }

  void _filterEtudiants(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        if (query.isEmpty) {
          _filteredEtudiants = List.from(_allEtudiants);
        } else {
          _filteredEtudiants =
              _allEtudiants.where((etudiant) {
                final fullName =
                    "${etudiant.firstName ?? ''} ${etudiant.lastName ?? ''}"
                        .toLowerCase();
                return fullName.contains(query.toLowerCase());
              }).toList();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
    listener: (context, state) {
      if (state is UnAuthenticated) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginPage()),
        );
      }
    },
    child:  Scaffold(
        key: _scaffoldKey,
        drawer: CustomDrawerWidget(uid: widget.uid),
        appBar: AppBar(
          backgroundColor: Colors.blue,
          leading: FutureBuilder<UserEntity?>(
            future: context.read<UserCubit>().getUserById(widget.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircleAvatar(
                  radius: 15,
                  backgroundColor: Colors.grey,
                  child: CircularProgressIndicator(color: Colors.white),
                );
              } else if (snapshot.hasError || snapshot.data == null) {
                return IconButton(
                  icon: const Icon(
                    Icons.person,
                    size: 30,
                    color: AppColors.backgroundColor,
                  ),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                );
              } else {
                final user = snapshot.data!;
                return IconButton(
                  icon: CircleAvatar(
                    radius: 15,
                    backgroundColor: Colors.white,
                    child:
                        user.photo != null
                            ? ClipOval(
                              child: Image.network(
                                user.photo!,
                                width: 30,
                                height: 30,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.person,
                                    size: 25,
                                    color: Colors.black,
                                  );
                                },
                              ),
                            )
                            : const Icon(
                              Icons.person,
                              size: 25,
                              color: Colors.black,
                            ),
                  ),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                );
              }
            },
          ),
          title: const Text(
            'Liste des enfants',
            style: TextStyle(fontSize: 22, color: AppColors.backgroundColor),
          ),
          centerTitle: true,
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Icon(
                Icons.notifications,
                size: 28,
                color: AppColors.backgroundColor,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.blue,
        body: BlocConsumer<EtudiantCubit, EtudiantState>(
          listener: (context, etudiantState) {
            if (etudiantState is EtudiantFailure) {
              Fluttertoast.showToast(
                msg:
                    etudiantState.error ??
                    "Erreur lors du chargement des enfants",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.CENTER,
                backgroundColor: Colors.red,
                textColor: Colors.white,
                fontSize: 16.0,
              );
            }
            if (etudiantState is EtudiantDeleted ||
                etudiantState is EtudiantUpdated) {
              Fluttertoast.showToast(
                msg:
                    etudiantState is EtudiantDeleted
                        ? "Enfant supprimé avec succès !"
                        : "Enfant mis à jour avec succès !",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.CENTER,
                backgroundColor:
                    etudiantState is EtudiantDeleted
                        ? Colors.red
                        : Colors.green,
                textColor: Colors.white,
                fontSize: 16.0,
              );
              /* context.read<EtudiantCubit>().getEtudiants(widget.uid); */
            }
          },
          builder: (context, state) {
            if (state is EtudiantLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is EtudiantLoaded) {
              _allEtudiants = state.etudiants;
              if (_filteredEtudiants.isEmpty &&
                  _searchController.text.isEmpty) {
                _filteredEtudiants = List.from(_allEtudiants);
              }
            }
            return Container(
              width: double.infinity,
              height: MediaQuery.of(context).size.height,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              margin: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text.rich(
                    TextSpan(
                      text: 'Vos enfants ',
                      style: TextStyle(fontSize: 20),
                      children: [
                        TextSpan(
                          text: 'inscrits',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: "Rechercher un enfant...",
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.blue),
                      ),
                    ),
                    onChanged: _filterEtudiants,
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child:
                        _filteredEtudiants.isEmpty
                            ? const Center(child: Text("Aucun enfant trouvé"))
                            : ListView.separated(
                              itemCount: _filteredEtudiants.length,
                              separatorBuilder:
                                  (context, index) => const Divider(
                                    color: Colors.grey,
                                    thickness: 1,
                                    height: 1,
                                  ),
                              itemBuilder: (context, index) {
                                final etudiant = _filteredEtudiants[index];
                                return _bodyItemWidget(etudiant);
                              },
                            ),
                  ),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              color: Colors.white,
              child: MyButton(
                widthValue: MediaQuery.of(context).size.width,
                heightValue: 45,
                text: "Continuer",
                textColor: const Color(0xFF52BBF3),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Dashboard(uid: widget.uid),
                    ),
                  );
                },
                borderColor: const Color(0xFF52BBF3),
                customBackgroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bodyItemWidget(EtudiantEntity etudiant) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) =>
                    DetailEtudiantPage(etudiant: etudiant, uid: widget.uid),
          ),
        );
      },
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        color: !etudiant.active! ? Colors.red : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                ),
                child: CircleAvatar(
                  radius: 20,
                  backgroundImage:
                      etudiant.photo != null
                          ? NetworkImage(etudiant.photo!)
                          : null,
                  child:
                      etudiant.photo == null
                          ? const Icon(
                            Icons.person,
                            size: 24,
                            color: Colors.grey,
                          )
                          : null,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        "${etudiant.firstName ?? 'Inconnu'} ${_capitalizeFirstName(etudiant.lastName ?? '')}",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color:
                              !etudiant.active! ? Colors.white : Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!etudiant.active!)
                      const Text(
                        "désactivé",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    color: !etudiant.active! ? Colors.white : Colors.grey,
                    size: 24,
                  ),
                  padding: EdgeInsets.zero,
                  onSelected: (value) {
                    switch (value) {
                      case 'supprimer':
                        if (etudiant.id != null) {
                          _deleteEtudiant(etudiant.id!);
                        }
                        break;
                    }
                  },
                  itemBuilder:
                      (BuildContext context) => [
                        const PopupMenuItem<String>(
                          value: 'supprimer',
                          child: Row(
                            children: [
                              Icon(Icons.delete),
                              SizedBox(width: 5),
                              Text('Supprimer'),
                            ],
                          ),
                        ),
                      ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteEtudiant(String etudiantId) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Center(child: Text("Suppression")),
            content: SizedBox(
              height: 100,
              child: const Center(
                child: Text("Êtes-vous sûr de vouloir supprimer cet enfant ?"),
              ),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            backgroundColor: Colors.white,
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
                    text: "Supprimer",
                    textColor: Colors.red,
                    onPressed: () => Navigator.pop(context, true),
                    borderColor: Colors.red,
                  ),
                ],
              ),
            ],
          ),
    );

    if (shouldDelete == true) {
      await context.read<EtudiantCubit>().deleteEtudiant(etudiantId);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ListePage(uid: widget.uid)),
      );
    }
  }
}
