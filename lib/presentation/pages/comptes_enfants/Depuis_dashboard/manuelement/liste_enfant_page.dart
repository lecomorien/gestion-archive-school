import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
import 'package:gestion_archive/presentation/pages/abonnement/abonnement_page.dart'; // Changé de OffrePage à AbonnementPage
import 'package:gestion_archive/presentation/pages/comptes_enfants/Depuis_dashboard/manuelement/ajout_enfant_page.dart';
import 'package:gestion_archive/presentation/pages/comptes_enfants/Depuis_dashboard/manuelement/edit_etudiant_page.dart';
import 'package:gestion_archive/presentation/pages/comptes_enfants/Depuis_dashboard/manuelement/detail_etudiant_page.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/drawer_widget.dart';

class ListeEnfantPage extends StatefulWidget {
  final String uid;
  const ListeEnfantPage({super.key, required this.uid});

  @override
  State<ListeEnfantPage> createState() => _ListeEnfantPageState();
}

class _ListeEnfantPageState extends State<ListeEnfantPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  Timer? _trialTimer;
  List<EtudiantEntity> _allEtudiants = [];
  List<EtudiantEntity> _filteredEtudiants = [];

  DateTime? _trialEndDate;
  int _minutesRemaining = 0;
  bool _isTrialActive = false;
  bool _isSubscribed = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    context.read<EtudiantCubit>().getEtudiants(widget.uid);
    _loadSubscriptionStatus();
    _trialTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_trialEndDate != null) {
        _calculateTrialTime();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    _trialTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadSubscriptionStatus() async {
    try {
      final abonnementSnapshot = await FirebaseFirestore.instance
          .collection('abonnements')
          .where('userId', isEqualTo: widget.uid)
          .where('status', whereIn: ['active', 'en_attente'])
          .limit(1)
          .get();

      if (abonnementSnapshot.docs.isNotEmpty) {
        final abonnementData = abonnementSnapshot.docs.first.data();
        final isTrial = abonnementData['isTrial'] as bool? ?? false;
        final endDateStr = isTrial
            ? abonnementData['trialEnd'] as String?
            : abonnementData['dateFin'] as String?;

        if (endDateStr != null) {
          final endDate = DateTime.parse(endDateStr);
          final now = DateTime.now();
          setState(() {
            if (now.isBefore(endDate)) {
              if (isTrial) {
                _isTrialActive = true;
                _trialEndDate = endDate;
                _calculateTrialTime();
              } else {
                _isSubscribed = true;
              }
            } else {
              _isTrialActive = false;
              _isSubscribed = false;
            }
          });
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Erreur lors du chargement des données d'abonnement : $e";
      });
    }
  }

  void _calculateTrialTime() {
    if (_trialEndDate != null) {
      try {
        final now = DateTime.now();
        final difference = _trialEndDate!.difference(now).inMinutes;
        setState(() {
          _minutesRemaining = difference > 0 ? difference : 0;
          _isTrialActive = difference > 0;
        });
      } catch (e) {
        setState(() {
          _errorMessage = "Erreur lors du calcul du temps d'essai : $e";
          _isTrialActive = false;
        });
      }
    }
  }

  void _showTrialEndedMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Expanded(
              child: Text(
                "Votre période d'essai est terminée, veuillez vous abonner pour profiter pleinement de toutes les fonctionnalités.",
                style: TextStyle(color: Colors.white),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AbonnementPage(uid: widget.uid)),
                );
              },
              child: const Text(
                "S'abonner",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  bool _canPerformActions() {
    if (_isTrialActive || _isSubscribed) {
      return true;
    } else {
      _showTrialEndedMessage();
      return false;
    }
  }

  void _onItemTapped(int index) {
    if (index == 2) {
      _scaffoldKey.currentState?.openDrawer();
    } else {
      setState(() {
        _selectedIndex = index;
      });
      switch (index) {
        case 0:
        case 1:
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => Dashboard(uid: widget.uid)),
          );
          break;
      }
    }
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
          _filteredEtudiants = _allEtudiants.where((etudiant) {
            final fullName =
                "${etudiant.lastName ?? ''} ${etudiant.firstName ?? ''} ".toLowerCase();
            return fullName.contains(query.toLowerCase());
          }).toList();
        }
      });
    });
  }

  void _showAddOptionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Choisir une option d'ajout"),
          content: SizedBox(
            height: 100,
            child: const Center(
              child: Text("Ajouter un enfant", style: TextStyle(fontSize: 18)),
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.white,
          actions: [
            MyButton(
              widthValue: 140,
              heightValue: 25,
              text: "Manuellement",
              textColor: Colors.blue,
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AjoutEnfantPage(uid: widget.uid),
                  ),
                );
              },
              borderColor: Colors.blue,
            ),
            MyButton(
              widthValue: 110,
              heightValue: 25,
              text: "Via Ecole",
              textColor: Colors.blue,
              onPressed: () {},
              borderColor: Colors.blue,
            ),
          ],
        );
      },
    );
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
      child: Scaffold(
        key: _scaffoldKey,
        drawer: CustomDrawerWidget(uid: widget.uid),
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => Dashboard(uid: widget.uid)),
            ),
            icon: Icon(Icons.arrow_back, color: AppColors.backgroundColor),
          ),
          title: Text(
            "Liste des enfants",
            style: TextStyle(fontSize: 22, color: AppColors.backgroundColor),
          ),
          centerTitle: true,
          backgroundColor: AppColors.primaryColor,
          elevation: 0,
        ),
        backgroundColor: Colors.blue,
        body: BlocConsumer<EtudiantCubit, EtudiantState>(
          listener: (context, etudiantState) {
            if (etudiantState is EtudiantFailure) {
              Fluttertoast.showToast(
                msg: etudiantState.error ?? "Erreur lors du chargement des enfants",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.CENTER,
                backgroundColor: Colors.red,
                textColor: Colors.white,
                fontSize: 16.0,
              );
            }
            if (etudiantState is EtudiantDeleted || etudiantState is EtudiantUpdated) {
              Fluttertoast.showToast(
                msg: etudiantState is EtudiantDeleted
                    ? "Enfant supprimé avec succès !"
                    : "Enfant mis à jour avec succès !",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.CENTER,
                backgroundColor: etudiantState is EtudiantDeleted ? Colors.red : Colors.green,
                textColor: Colors.white,
                fontSize: 16.0,
              );
            }
          },
          builder: (context, state) {
            if (state is EtudiantLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is EtudiantLoaded) {
              _allEtudiants = state.etudiants;
              if (_filteredEtudiants.isEmpty && _searchController.text.isEmpty) {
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
                  SizedBox(
                    height: 40,
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: "Rechercher un enfant...",
                        prefixIcon: const Icon(Icons.search, color: Colors.grey),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: Colors.grey),
                                onPressed: () {
                                  _searchController.clear();
                                  _filterEtudiants('');
                                },
                              )
                            : null,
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
                  ),
                  const SizedBox(height: 10),
                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  Expanded(
                    child: _filteredEtudiants.isEmpty
                        ? const Center(child: Text("Aucun enfant trouvé"))
                        : ListView.separated(
                            itemCount: _filteredEtudiants.length,
                            separatorBuilder: (context, index) => const Divider(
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
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            if (!_canPerformActions()) return;
            _showAddOptionDialog();
          },
          backgroundColor: Colors.blue,
          child: const Icon(Icons.add, size: 20, color: AppColors.backgroundColor),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.blue,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
          ),
          child: BottomNavigationBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white70,
            currentIndex: _selectedIndex > 1 ? 0 : _selectedIndex,
            onTap: _onItemTapped,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
              BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Recherche'),
              BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Menu'),
            ],
          ),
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
            builder: (context) => DetailEtudiantPage(etudiant: etudiant, uid: widget.uid),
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
                  backgroundImage: etudiant.photo != null ? NetworkImage(etudiant.photo!) : null,
                  child: etudiant.photo == null
                      ? const Icon(Icons.person, size: 24, color: Colors.grey)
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
                          color: !etudiant.active! ? Colors.white : Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!etudiant.active!)
                      const Text(
                        "désactivé",
                        style: TextStyle(
                          fontSize: 14,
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
                      case 'afficher':
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailEtudiantPage(
                              etudiant: etudiant,
                              uid: widget.uid,
                            ),
                          ),
                        );
                        break;
                      case 'modifier':
                        if (!_canPerformActions()) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditEtudiantPage(
                              etudiant: etudiant,
                              uid: widget.uid,
                            ),
                          ),
                        );
                        break;
                      case 'supprimer':
                        if (etudiant.id != null) {
                          _deleteEtudiant(etudiant.id!);
                        }
                        break;
                      case 'toggleActive':
                        if (etudiant.id != null) {
                          _toggleActiveStatus(etudiant.id!, !etudiant.active!);
                        }
                        break;
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    const PopupMenuItem<String>(
                      value: 'afficher',
                      child: Row(
                        children: [
                          Icon(Icons.visibility),
                          SizedBox(width: 5),
                          Text('Afficher'),
                        ],
                      ),
                    ),
                    const PopupMenuItem<String>(
                      value: 'modifier',
                      child: Row(
                        children: [
                          Icon(Icons.edit),
                          SizedBox(width: 5),
                          Text('Modifier'),
                        ],
                      ),
                    ),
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
                    PopupMenuItem<String>(
                      value: 'toggleActive',
                      child: Row(
                        children: [
                          Icon(
                            etudiant.active != null && !etudiant.active!
                                ? Icons.check_circle
                                : Icons.remove_circle,
                          ),
                          SizedBox(width: 5),
                          Text(
                            etudiant.active != null && !etudiant.active! ? 'Activer' : 'Désactiver',
                          ),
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
    if (!_canPerformActions()) return;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Center(child: Text("Suppression")),
        content: SizedBox(
          height: 100,
          child: const Center(
            child: Text(
              "Êtes-vous sûr de vouloir supprimer cet enfant ? Vous allez supprimer aussi les documents liés à cet enfant.",
            ),
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: Colors.white,
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              MyButton(
                widthValue: 100,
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

      final querySnapshot = await FirebaseFirestore.instance
          .collection('documents')
          .where('etudiantId', isEqualTo: etudiantId)
          .get();

      for (var doc in querySnapshot.docs) {
        await doc.reference.delete();
      }
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ListeEnfantPage(uid: widget.uid)),
      );
    }
  }

  Future<void> _toggleActiveStatus(String etudiantId, bool newActiveStatus) async {
    if (!_canPerformActions()) return;

    try {
      await FirebaseFirestore.instance
          .collection('etudiants')
          .doc(etudiantId)
          .update({'active': newActiveStatus});

      final querySnapshot = await FirebaseFirestore.instance
          .collection('documents')
          .where('etudiantId', isEqualTo: etudiantId)
          .get();

      for (var doc in querySnapshot.docs) {
        await doc.reference.update({'active': newActiveStatus});
      }

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ListeEnfantPage(uid: widget.uid)),
      );

      Fluttertoast.showToast(
        msg: newActiveStatus ? "Étudiant activé avec succès !" : "Étudiant désactivé avec succès !",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        backgroundColor: newActiveStatus ? Colors.green : Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Erreur lors du changement de statut : $e",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  }
}