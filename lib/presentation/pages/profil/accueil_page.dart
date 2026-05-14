import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/user/user_cubit.dart';
import 'package:gestion_archive/presentation/pages/abonnement/abonnement_page.dart';
import 'package:gestion_archive/presentation/pages/abonnement/cancel_subscription_page.dart';
import 'package:gestion_archive/presentation/pages/abonnement/facturation_details_page.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/pages/profil/data_privacy_settings_page.dart';
import 'package:gestion_archive/presentation/pages/profil/display_profile_page.dart';
import 'package:gestion_archive/presentation/widgets/drawer_widget.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

class AccueilPage extends StatefulWidget {
  final String uid;
  const AccueilPage({super.key, required this.uid});

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  UserEntity? _user;
  bool _isLoading = true;
  String? _errorMessage;
  String? _typeAbonnement = 'Pas encore abonné';
  DateTime? _subscriptionEndDate;
  bool _isTrial = false;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('fr_FR', null).then((_) {
      setState(() {});
    });
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final userCubit = context.read<UserCubit>();
      _user = await userCubit.getUserById(widget.uid);
      if (_user == null) {
        setState(() {
          _errorMessage = "Utilisateur non trouvé dans la base de données.";
          _isLoading = false;
        });
        return;
      }

      // Fetch subscription data from Firestore
      final subscriptionSnapshot =
          await FirebaseFirestore.instance
              .collection('abonnements')
              .where('userId', isEqualTo: widget.uid)
              .where('status', whereIn: ['active', 'en_attente'])
              .orderBy('createdAt', descending: true)
              .limit(1)
              .get();

      if (subscriptionSnapshot.docs.isNotEmpty) {
        final subscriptionData = subscriptionSnapshot.docs.first.data();
        _isTrial = subscriptionData['isTrial'] as bool? ?? false;
        final endDateStr =
            _isTrial
                ? subscriptionData['trialEnd'] as String?
                : subscriptionData['dateDebut'] as String?;
        final typeAbonnementId =
            subscriptionData['typeAbonnementId'] as String?;

        if (endDateStr != null) {
          try {
            _subscriptionEndDate = DateTime.parse(endDateStr);
          } catch (e) {
            setState(() {
              _errorMessage = "Erreur lors du parsing de la date de fin : $e";
            });
          }
        }

        // Fetch offer details to get the subscription type name
        if (typeAbonnementId != null && typeAbonnementId.isNotEmpty) {
          final offerSnapshot =
              await FirebaseFirestore.instance
                  .collection('offres')
                  .doc(typeAbonnementId)
                  .get();
          if (offerSnapshot.exists) {
            _typeAbonnement =
                offerSnapshot.data()?['libelle']?.toString() ?? 'Inconnu';
          } else {
            _typeAbonnement = _isTrial ? 'Essai' : 'Inconnu';
          }
        } else {
          _typeAbonnement = _isTrial ? 'Essai' : 'Pas encore abonné';
        }
      } else {
        setState(() {
          _typeAbonnement = 'Pas encore abonné';
          _subscriptionEndDate = null;
          _isTrial = false;
        });
      }
    } catch (e) {
      if (e.toString().contains('failed-precondition') &&
          e.toString().contains('requires an index')) {
        setState(() {
          _errorMessage =
              "Une erreur de configuration est survenue. Veuillez contacter l'administrateur pour créer un index Firestore.";
        });
      } else {
        setState(() {
          _errorMessage =
              "Erreur lors du chargement des données utilisateur : $e";
        });
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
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

  String _maskPassword(String? password) {
    if (password == null || password.isEmpty) return '********';
    return '*' * (password.length > 8 ? 8 : password.length);
  }

  String _formatEndDate(DateTime? endDate) {
    if (endDate == null) return 'Non défini (pas d\'abonnement)';
    return DateFormat('dd MMMM yyyy', 'fr_FR').format(endDate);
  }

  String _capitalize(String? text) {
    if (text == null || text.isEmpty) return 'Inconnu';
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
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
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Dashboard(uid: widget.uid),
                ),
              );
            },
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.backgroundColor,
            ),
          ),
          title: const Text(
            "Compte",
            style: TextStyle(fontSize: 22, color: AppColors.backgroundColor),
          ),
          centerTitle: true,
          backgroundColor: AppColors.primaryColor,
          elevation: 0,
        ),
        backgroundColor: Colors.blue,
        body:
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? Center(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                  ),
                )
                : Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  margin: const EdgeInsets.only(top: 10),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text.rich(
                          TextSpan(
                            text: 'Compte',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Chip(
                          label: Text(
                            _isTrial
                                ? 'Période d\'essai'
                                : 'Membre depuis ${_formatEndDate(_subscriptionEndDate)}',
                            style: const TextStyle(color: Colors.white),
                          ),
                          backgroundColor: Colors.purple,
                        ),
                        const SizedBox(height: 5),
                        SizedBox(
                          width: double.infinity,
                          child: Card(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Vous avez plusieurs possibilités.',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text('Changer d\'offre'),
                                  const Text('Gérer votre mode de paiement'),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      const Text("Rendez-vous sur "),
                                      const SizedBox(width: 5),
                                      InkWell(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (context) => AbonnementPage(
                                                    uid: widget.uid,
                                                  ),
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          "Voir Offre",
                                          style: TextStyle(
                                            color: Colors.red,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Card(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'ABONNEMENT ET FACTURATION',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(_user?.email ?? 'Non renseigné'),
                                Text(
                                  'Mot de passe : ${_maskPassword(_user?.password)}',
                                ),
                                Text(
                                  'Téléphone : ${_user?.phone ?? 'Non renseigné'}',
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.credit_card,
                                      color: Colors.red,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _user?.stripeCustomerId != null
                                          ? 'Enregistré via Stripe'
                                          : 'Non renseigné',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _isTrial
                                      ? 'Fin de la période d\'essai : ${_formatEndDate(_subscriptionEndDate)}'
                                      : 'Prochaine date de facturation : ${_formatEndDate(_subscriptionEndDate)}',
                                ),
                                ListTile(
                                  title: const Text('Détails de facturation'),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) => FacturationDetailsPage(
                                              uid: widget.uid,
                                            ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Card(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 2,
                          child: ListTile(
                            title: const Text("DÉTAILS DE L'OFFRE"),
                            subtitle: Row(
                              children: [
                                Text(_isTrial ? "Essai" : "Standard "),
                                Chip(
                                  label: Text(
                                    _capitalize(_typeAbonnement),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor: Colors.black12,
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Card(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12, bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    'PARAMETRE',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                const Divider(height: 1),
                                ListTile(
                                  title: const Text(
                                    'Afficher les données du profil',
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) => DisplayProfilePage(
                                              uid: widget.uid,
                                            ),
                                      ),
                                    );
                                  },
                                ),
                                const Divider(height: 1),
                                ListTile(
                                  title: const Text(
                                    'Paramètres de données et de confidentialité',
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) => DataPrivacySettingsPage(
                                              uid: widget.uid,
                                            ),
                                      ),
                                    );
                                  },
                                ),
                                const Divider(height: 1),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0,
                                    vertical: 8.0,
                                  ),
                                  child: Center(
                                    child: SizedBox(
                                      width:
                                          MediaQuery.of(context).size.width *
                                          0.6,
                                      height: 40,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (_) => CancelSubscriptionPage(
                                                    uid: widget.uid,
                                                  ),
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          foregroundColor: Colors.red,
                                          backgroundColor: Colors.white,
                                          side: const BorderSide(
                                            color: Colors.red,
                                            width: 1,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          elevation: 0,
                                        ),
                                        child: const Text(
                                          'Résilier l\'abonnement',
                                          style: TextStyle(
                                            color: Colors.red,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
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
              BottomNavigationBarItem(
                icon: Icon(Icons.search),
                label: 'Recherche',
              ),
              BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Menu'),
            ],
          ),
        ),
      ),
    );
  }
}
