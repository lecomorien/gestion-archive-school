/* import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/drawer_widget.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class ConfirmationPaiementPage extends StatefulWidget {
  final String uid;
  final String offreId;
  final String montant;
  final String date;
  final String typeAbonnement;
  const ConfirmationPaiementPage({
    super.key,
    required this.uid,
    required this.offreId,
    required this.montant,
    required this.date,
    required this.typeAbonnement,
  });

  @override
  State<ConfirmationPaiementPage> createState() =>
      _ConfirmationPaiementPageState();
}

class _ConfirmationPaiementPageState extends State<ConfirmationPaiementPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  String? _offreLabel;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('fr_FR', null).then((_) {
      setState(() {});
    });
    _fetchOffreDetails();
    _calculateEndDate();
  }

  Future<void> _fetchOffreDetails() async {
    try {
      final offreDoc =
          await FirebaseFirestore.instance
              .collection('offres')
              .doc(widget.offreId)
              .get();
      if (offreDoc.exists) {
        setState(() {
          _offreLabel = offreDoc.data()?['libelle'] ?? 'Offre inconnue';
        });
      }
    } catch (e) {
      setState(() {
        _offreLabel = 'Erreur lors du chargement de l\'offre';
      });
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur : $e")));
    }
  }

  void _calculateEndDate() {
    final startDate = DateTime.parse(widget.date);
    setState(() {
      _endDate =
          widget.typeAbonnement.toLowerCase() == 'mensuel'
              ? DateTime(startDate.year, startDate.month + 1, startDate.day)
              : DateTime(startDate.year + 1, startDate.month, startDate.day);
    });
  }

  void _onItemTapped(int index) {
    if (index == 2) {
      _scaffoldKey.currentState?.openDrawer();
    } else {
      setState(() {
        _selectedIndex = index;
      });
      if (index == 0 || index == 1) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => Dashboard(uid: widget.uid)),
        );
      }
    }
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
        backgroundColor: Colors.blue,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: AppColors.backgroundColor),
          ),
          title: Text(
            "Confirmation de paiement",
            style: TextStyle(fontSize: 22, color: AppColors.backgroundColor),
          ),
          centerTitle: true,
          backgroundColor: Colors.blue,
          elevation: 0,
        ),
        body: Container(
          color: Colors.blue,
          child: Center(
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 20.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 80.0,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Paiement réussi !",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    _buildDetailRow("Montant: ${widget.montant} EUR"),
                    _buildDetailRow("Offre: $_offreLabel"),
                    _buildDetailRow(
                      "Durée de validité: ${widget.typeAbonnement.toLowerCase() == 'mensuel' ? '1 mois' : '1 an'}",
                    ),
                    _buildDetailRow(
                      "Date de fin estimée: ${DateFormat('dd/MM/yyyy', 'fr_FR').format(_endDate!)}",
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Dashboard(uid: widget.uid),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        "Retour à l'accueil",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(color: Colors.blue),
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

  Widget _buildDetailRow(String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 16, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
 */

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/domain/entities/offre_entity.dart';
import 'package:gestion_archive/domain/entities/type_abonnement_entity.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/offre/offre_cubit.dart';
import 'package:gestion_archive/presentation/cubit/type_abonnement/type_abonnement_cubit.dart';
import 'package:gestion_archive/presentation/pages/abonnement/web_view_screen.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/drawer_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class AbonnementPage extends StatefulWidget {
  final String uid;
  const AbonnementPage({super.key, required this.uid});

  @override
  State<AbonnementPage> createState() => _AbonnementPageState();
}

class _AbonnementPageState extends State<AbonnementPage>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  bool _isSubscribed = false;
  bool _isTrial = false;
  bool _isTrialExpired = false;
  String? _activePlan;
  String? _selectedOfferId;
  String? _userName;
  String? _userEmail;
  DateTime? _subscriptionEndDate;
  late OffreCubit _offreCubit;
  late TypeAbonnementCubit _typeAbonnementCubit;
  Map<String, dynamic>? _offreData;
  String? _typeAbonnement;
  String? _statusMessage;
  late AnimationController _animationController;
  bool _isUpdating = false; // Nouvelle variable pour indiquer une mise à jour en cours
  final String apiUrl = dotenv.env['API_URL'] ?? '';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500),
    );
    _offreCubit = context.read<OffreCubit>()..fetchOffres();
    _typeAbonnementCubit =
        context.read<TypeAbonnementCubit>()..fetchTypeAbonnements();
    _loadUserAndSubscriptionData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadUserAndSubscriptionData() async {
    try {
      // Charger les données utilisateur
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.uid)
          .get();
      final userData = userDoc.data();
      if (userData != null) {
        setState(() {
          _userName = userData['firstName'] ?? 'Utilisateur';
          _userEmail = userData['email'] ?? 'Non renseigné';
        });
      }

      // Charger les données d'abonnement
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
        final typeAbonnementId = abonnementData['typeAbonnementId'] as String?;

        setState(() {
          _isTrial = isTrial;
          _isSubscribed = !isTrial && endDateStr != null;
          _activePlan = isTrial
              ? 'essai'
              : typeAbonnementId?.toLowerCase() ?? 'inconnu';
          if (endDateStr != null) {
            try {
              _subscriptionEndDate = DateTime.parse(endDateStr);
              // Vérifier si l'essai est expiré
              if (isTrial && _subscriptionEndDate!.isBefore(DateTime.now())) {
                _isTrial = false;
                _isTrialExpired = true;
                _isSubscribed = false;
                _activePlan = null;
              }
            } catch (e) {
              _statusMessage = 'Erreur lors du parsing de la date de fin : $e';
            }
          }
        });
      } else {
        // Aucun abonnement ou essai, démarrer un essai si nécessaire
        final response = await http.post(
          Uri.parse('$apiUrl/start-trial'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'userId': widget.uid}),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          setState(() {
            _isTrial = true;
            _isSubscribed = false;
            _activePlan = 'essai';
            _subscriptionEndDate = DateTime.parse(data['trialEnd']);
            if (_subscriptionEndDate!.isBefore(DateTime.now())) {
              _isTrial = false;
              _isTrialExpired = true;
              _activePlan = null;
            }
          });
        } else {
          setState(() {
            _statusMessage = 'Erreur lors du démarrage de l\'essai : ${response.body}';
          });
        }
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Erreur lors du chargement des données : $e';
      });
    }
  }

  Future<void> _handleSubscription() async {
    if (_selectedOfferId == null || _offreData == null || _typeAbonnement == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Veuillez sélectionner une offre.')),
      );
      return;
    }

    setState(() {
      _isUpdating = true; // Indiquer que la mise à jour est en cours
      _statusMessage = null;
    });

    final url = _isSubscribed
        ? Uri.parse('$apiUrl/update-subscription')
        : Uri.parse('$apiUrl/create-checkout-session');

    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken();
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'plan': _typeAbonnement,
          'offreId': _selectedOfferId,
          'userId': widget.uid,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (_isSubscribed) {
          // Recharger les données après la modification
          await _loadUserAndSubscriptionData();
          setState(() {
            _statusMessage = data['message'];
          });
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'])));
        } else {
          final checkoutUrl = data['url'];
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WebViewScreen(url: checkoutUrl),
            ),
          );
        }
      } else {
        setState(() {
          _statusMessage = 'Erreur : ${jsonDecode(response.body)['error']}';
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_statusMessage!)));
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Erreur lors de la gestion de l\'abonnement : $e';
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_statusMessage!)));
    } finally {
      setState(() {
        _isUpdating = false; // Terminer l'état de mise à jour
      });
    }
  }

  Future<void> _cancelSubscription() async {
    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken();
      final response = await http.post(
        Uri.parse('$apiUrl/cancel-subscription'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'userId': widget.uid}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _isSubscribed = false;
          _isTrial = false;
          _isTrialExpired = false;
          _activePlan = null;
          _subscriptionEndDate = null;
          _statusMessage = data['message'];
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'])));
      } else {
        setState(() {
          _statusMessage =
              'Erreur lors de la résiliation : ${jsonDecode(response.body)['error']}';
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_statusMessage!)));
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Erreur lors de la résiliation : $e';
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_statusMessage!)));
    }
  }

  void _onItemTapped(int index) {
    if (index == 2) {
      _scaffoldKey.currentState?.openDrawer();
    } else {
      setState(() {
        _selectedIndex = index;
      });
      if (index == 0 || index == 1) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => Dashboard(uid: widget.uid)),
        );
      }
    }
  }

  String _getOfferDetails(OffreEntity? offre, TypeAbonnementEntity? typeAbonnement) {
    if (offre == null || typeAbonnement == null) return 'Offre non sélectionnée';
    final periode = typeAbonnement.libelle.toLowerCase() == 'mensuel' ? 'mois' : 'an';
    return '${offre.libelle} - ${offre.prix}€/$periode';
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => _offreCubit),
        BlocProvider(create: (_) => _typeAbonnementCubit),
      ],
      child: BlocListener<AuthCubit, AuthState>(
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
          backgroundColor: Colors.blue,
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Dashboard(uid: widget.uid),
                ),
              ),
              icon: Icon(Icons.arrow_back, color: AppColors.backgroundColor),
            ),
            title: Text(
              _isSubscribed
                  ? "Gérer votre abonnement"
                  : _isTrial
                      ? "Période d'essai"
                      : _isTrialExpired
                          ? "Votre période d'essai a expiré"
                          : "Souscrire un abonnement",
              style: TextStyle(fontSize: 22, color: AppColors.backgroundColor),
            ),
            centerTitle: true,
            backgroundColor: Colors.blue,
            elevation: 0,
            actions: [
              IconButton(
                icon: Icon(
                  Icons.notifications,
                  color: AppColors.backgroundColor,
                ),
                onPressed: () => Navigator.pushNamed(context, '/notifications'),
              ),
            ],
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              return Container(
                height: constraints.maxHeight,
                margin: const EdgeInsets.only(top: 10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(constraints.maxWidth * 0.05),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Bienvenue, $_userName!",
                        style: TextStyle(
                          fontSize: constraints.maxWidth * 0.05,
                          fontWeight: FontWeight.bold,
                        ),
                      ).animate().fadeIn(duration: 500.ms),
                      Text(
                        "Email: $_userEmail",
                        style: TextStyle(
                          fontSize: constraints.maxWidth * 0.04,
                          color: Colors.grey,
                        ),
                      ).animate().fadeIn(duration: 600.ms, delay: 100.ms),
                      SizedBox(height: constraints.maxHeight * 0.02),
                      Text(
                        _isSubscribed
                            ? "Votre abonnement actuel"
                            : _isTrial
                                ? "Vous êtes en période d'essai"
                                : _isTrialExpired
                                    ? "Votre période d'essai a expiré"
                                    : "Choisissez votre abonnement",
                        style: TextStyle(
                          fontSize: constraints.maxWidth * 0.05,
                          fontWeight: FontWeight.bold,
                        ),
                      ).animate().fadeIn(duration: 700.ms, delay: 200.ms),
                      SizedBox(height: constraints.maxHeight * 0.02),
                      if (_isSubscribed && _activePlan != null)
                        Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(constraints.maxWidth * 0.04),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Plan : ${_activePlan!.toUpperCase()}",
                                  style: TextStyle(
                                    fontSize: constraints.maxWidth * 0.045,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (_subscriptionEndDate != null)
                                  Text(
                                    "Expire le : ${DateFormat('dd/MM/yyyy').format(_subscriptionEndDate!)}",
                                    style: TextStyle(
                                      fontSize: constraints.maxWidth * 0.04,
                                      color: Colors.grey,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ).animate().slideY(begin: 0.2, end: 0, duration: 600.ms),
                      if (_isTrial && _subscriptionEndDate != null)
                        Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(constraints.maxWidth * 0.04),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Période d'essai",
                                  style: TextStyle(
                                    fontSize: constraints.maxWidth * 0.045,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "Expire le : ${DateFormat('dd/MM/yyyy HH:mm').format(_subscriptionEndDate!)}",
                                  style: TextStyle(
                                    fontSize: constraints.maxWidth * 0.04,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ).animate().slideY(begin: 0.2, end: 0, duration: 600.ms),
                      if (_isTrialExpired)
                        Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                            side: BorderSide(color: Colors.red, width: 2),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(constraints.maxWidth * 0.04),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Votre période d'essai a expiré",
                                  style: TextStyle(
                                    fontSize: constraints.maxWidth * 0.045,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                                Text(
                                  "Veuillez souscrire à un abonnement pour continuer à utiliser les fonctionnalités.",
                                  style: TextStyle(
                                    fontSize: constraints.maxWidth * 0.04,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ).animate().slideY(begin: 0.2, end: 0, duration: 600.ms),
                      SizedBox(height: constraints.maxHeight * 0.02),
                      if (_isUpdating)
                        Center(child: CircularProgressIndicator()),
                      BlocBuilder<OffreCubit, OffreState>(
                        builder: (context, state) {
                          if (state is OffreLoading) {
                            return Center(child: CircularProgressIndicator());
                          } else if (state is OffreError) {
                            return Center(child: Text("Erreur: ${state.message}"));
                          } else if (state is OffreLoaded) {
                            return BlocBuilder<TypeAbonnementCubit, TypeAbonnementState>(
                              builder: (context, typeState) {
                                if (typeState is TypeAbonnementLoading) {
                                  return Center(child: CircularProgressIndicator());
                                } else if (typeState is TypeAbonnementError) {
                                  return Center(child: Text("Erreur: ${typeState.message}"));
                                } else if (typeState is TypeAbonnementLoaded) {
                                  final typeAbonnements = {for (var type in typeState.types) type.id: type};
                                  final offres = state.offres;
                                  return Wrap(
                                    spacing: constraints.maxWidth * 0.02,
                                    runSpacing: constraints.maxHeight * 0.02,
                                    children: offres.map((offre) {
                                      final typeAbonnement = typeAbonnements[offre.typeAbonnementId];
                                      final isCurrentPlan =
                                          _activePlan == typeAbonnement?.libelle.toLowerCase() && !_isTrial;
                                      final isAnnual =
                                          typeAbonnement?.libelle.toLowerCase() == 'annuel';
                                      return SizedBox(
                                        width: constraints.maxWidth > 600
                                            ? constraints.maxWidth * 0.45
                                            : constraints.maxWidth * 0.9,
                                        child: Card(
                                          elevation: 5,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(15),
                                            side: BorderSide(
                                              color: isCurrentPlan ? Colors.green : Colors.grey.shade200,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: EdgeInsets.all(constraints.maxWidth * 0.04),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(
                                                      offre.libelle,
                                                      style: TextStyle(
                                                        fontSize: constraints.maxWidth * 0.045,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                    if (isAnnual)
                                                      Chip(
                                                        label: Text('Économisez 15%'),
                                                        backgroundColor: Colors.green.shade100,
                                                        labelStyle: TextStyle(
                                                          fontSize: constraints.maxWidth * 0.035,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                                Text(
                                                  _getOfferDetails(offre, typeAbonnement),
                                                  style: TextStyle(
                                                    fontSize: constraints.maxWidth * 0.04,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                                SizedBox(height: constraints.maxHeight * 0.01),
                                                Text(
                                                  offre.description,
                                                  style: TextStyle(
                                                    fontSize: constraints.maxWidth * 0.035,
                                                  ),
                                                ),
                                                SizedBox(height: constraints.maxHeight * 0.01),
                                                ...offre.avantage.map(
                                                  (avantage) => Padding(
                                                    padding: EdgeInsets.only(bottom: constraints.maxHeight * 0.005),
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons.check_circle,
                                                          size: constraints.maxWidth * 0.04,
                                                          color: Colors.green,
                                                        ),
                                                        SizedBox(width: constraints.maxWidth * 0.02),
                                                        Expanded(
                                                          child: Text(
                                                            avantage,
                                                            style: TextStyle(
                                                              fontSize: constraints.maxWidth * 0.035,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(height: constraints.maxHeight * 0.02),
                                                ElevatedButton(
                                                  onPressed: isCurrentPlan || _isUpdating
                                                      ? null
                                                      : () {
                                                          setState(() {
                                                            _selectedOfferId = offre.id;
                                                            _offreData = {
                                                              'prix': offre.prix,
                                                              'libelle': offre.libelle,
                                                              'description': offre.description,
                                                              'avantage': offre.avantage,
                                                            };
                                                            _typeAbonnement = typeAbonnement?.libelle.toLowerCase();
                                                          });
                                                          _handleSubscription();
                                                        },
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        isCurrentPlan || _isUpdating ? Colors.grey : Colors.blue,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(10),
                                                    ),
                                                    padding: EdgeInsets.symmetric(
                                                      vertical: constraints.maxHeight * 0.015,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    isCurrentPlan
                                                        ? 'Plan Actuel'
                                                        : _isTrial || _isTrialExpired
                                                            ? 'Souscrire maintenant'
                                                            : _isSubscribed
                                                                ? 'Modifier l\'abonnement'
                                                                : 'Souscrire maintenant',
                                                    style: TextStyle(
                                                      fontSize: constraints.maxWidth * 0.04,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ).animate(
                                                  controller: _animationController,
                                                  effects: [
                                                    ScaleEffect(
                                                      begin: Offset(1, 1),
                                                      end: Offset(1.05, 1.05),
                                                      duration: 200.ms,
                                                      curve: Curves.easeInOut,
                                                    ),
                                                  ],
                                                  onPlay: (controller) =>
                                                      controller.repeat(reverse: true, period: 1000.ms),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
                                    }).toList(),
                                  );
                                }
                                return Center(child: Text("Aucun type d'abonnement disponible"));
                              },
                            );
                          }
                          return Center(child: Text("Aucune offre disponible"));
                        },
                      ),
                      SizedBox(height: constraints.maxHeight * 0.02),
                      if (_isSubscribed || _isTrial || _isTrialExpired)
                        Center(
                          child: TextButton(
                            onPressed: (_isSubscribed || _isTrial) ? _cancelSubscription : null,
                            child: Text(
                              'Résilier l\'abonnement',
                              style: TextStyle(
                                fontSize: constraints.maxWidth * 0.04,
                                color: (_isSubscribed || _isTrial) ? Colors.red : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ).animate().fadeIn(duration: 700.ms, delay: 300.ms),
                        ),
                      if (_statusMessage != null)
                        Padding(
                          padding: EdgeInsets.all(constraints.maxWidth * 0.02),
                          child: Text(
                            _statusMessage!,
                            style: TextStyle(
                              fontSize: constraints.maxWidth * 0.04,
                              color: Colors.red,
                            ),
                          ),
                        ).animate().fadeIn(duration: 700.ms, delay: 400.ms),
                      SizedBox(height: constraints.maxHeight * 0.02),
                      Center(
                        child: Text(
                          'Paiement sécurisé par Stripe',
                          style: TextStyle(
                            fontSize: constraints.maxWidth * 0.035,
                            color: Colors.grey,
                          ),
                        ),
                      ).animate().fadeIn(duration: 800.ms, delay: 500.ms),
                    ],
                  ),
                ),
              );
            },
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(color: Colors.blue),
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
      ),
    );
  }
}