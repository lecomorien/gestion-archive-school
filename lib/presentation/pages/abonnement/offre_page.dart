import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/offre/offre_cubit.dart';
import 'package:gestion_archive/presentation/cubit/type_abonnement/type_abonnement_cubit.dart';
import 'package:gestion_archive/presentation/cubit/user/user_cubit.dart';
import 'package:gestion_archive/presentation/pages/abonnement/paiement_page.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/drawer_widget.dart';
import 'package:http/http.dart' as http;

class OffrePage extends StatefulWidget {
  final String uid;
  const OffrePage({super.key, required this.uid});

  @override
  State<OffrePage> createState() => _OffrePageState();
}

class _OffrePageState extends State<OffrePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  late OffreCubit _offreCubit;
  late TypeAbonnementCubit _typeAbonnementCubit;
  UserEntity? _user;
  bool _isLoading = false;
  String? _status;
  final String apiUrl = dotenv.env['API_URL'] ?? '';

  @override
  void initState() {
    super.initState();
    _offreCubit = context.read<OffreCubit>()..fetchOffres();
    _typeAbonnementCubit =
        context.read<TypeAbonnementCubit>()..fetchTypeAbonnements();
    _loadUser();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadUser() async {
    try {
      setState(() => _isLoading = true);
      final result = await context.read<UserCubit>().getUserById(widget.uid);
      if (result != null) {
        setState(() {
          _user = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur lors du chargement de l'utilisateur : $e"),
        ),
      );
    }
  }

  Future<void> _createCheckoutSession(String plan, String offreId) async {
    print('Creating checkout session with customerId: ${widget.uid}');
    final url = Uri.parse(
      '$apiUrl/create-checkout-session',
    ); // Replace with your backend URL
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'plan': plan,
          'offreId': offreId,
          'userId': widget.uid,
          // If you have an existing customer
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final checkoutUrl = data['url'];
        // Navigate to WebViewScreen instead of launching URL
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebViewScreen(url: checkoutUrl),
          ),
        );
      } else {
        setState(() {
          _status = 'Error: ${jsonDecode(response.body)['error']}';
        });
      }
    } catch (e) {
      setState(() {
        _status = 'Error creating session: $e';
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

  String _capitalizeSentence(String sentence) {
    if (sentence.isEmpty) return sentence;
    return sentence[0].toUpperCase() + sentence.substring(1);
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
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.arrow_back, color: AppColors.backgroundColor),
            ),
            title: Text(
              "Offres",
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
                  : Container(
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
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
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'Choisissez votre abonnement',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          BlocBuilder<OffreCubit, OffreState>(
                            builder: (context, state) {
                              if (state is OffreLoading) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              } else if (state is OffreError) {
                                return Center(
                                  child: Text("Erreur: ${state.message}"),
                                );
                              } else if (state is OffreLoaded) {
                                return BlocBuilder<
                                  TypeAbonnementCubit,
                                  TypeAbonnementState
                                >(
                                  builder: (context, typeState) {
                                    if (typeState is TypeAbonnementLoading) {
                                      return const Center(
                                        child: CircularProgressIndicator(),
                                      );
                                    } else if (typeState
                                        is TypeAbonnementError) {
                                      return Center(
                                        child: Text(
                                          "Erreur: ${typeState.message}",
                                        ),
                                      );
                                    } else if (typeState
                                        is TypeAbonnementLoaded) {
                                      final typeAbonnements = {
                                        for (var type in typeState.types)
                                          type.id: type,
                                      };
                                      return Column(
                                        children:
                                            state.offres.map((offre) {
                                              final typeAbonnement =
                                                  typeAbonnements[offre
                                                      .typeAbonnementId];
                                              final periode =
                                                  typeAbonnement != null &&
                                                          typeAbonnement.libelle
                                                                  .toLowerCase() ==
                                                              'mensuel'
                                                      ? 'mois'
                                                      : 'an';

                                              final isAnnuel = periode == 'an';
                                              final List<String>
                                              avantagesToDisplay = List.from(
                                                offre.avantage,
                                              );
                                              if (isAnnuel) {
                                                avantagesToDisplay.add(
                                                  "Réduction de 15% sur le prix total.",
                                                );
                                              }
                                              return Column(
                                                children: [
                                                  Card(
                                                    color: Colors.white,
                                                    shape: RoundedRectangleBorder(
                                                      side: BorderSide(
                                                        color:
                                                            Colors
                                                                .grey
                                                                .shade300,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                    elevation: 2,
                                                    margin:
                                                        const EdgeInsets.symmetric(
                                                          vertical: 10,
                                                        ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            16,
                                                          ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text(
                                                            offre.libelle,
                                                            style:
                                                                const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 16,
                                                                  color:
                                                                      Colors
                                                                          .black,
                                                                ),
                                                            textAlign:
                                                                TextAlign
                                                                    .center,
                                                          ),
                                                          const SizedBox(
                                                            height: 8,
                                                          ),
                                                          Text(
                                                            typeAbonnement !=
                                                                    null
                                                                ? '${offre.prix}€/$periode'
                                                                : '${offre.prix}€/période inconnue',
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 14,
                                                                  color:
                                                                      Colors
                                                                          .grey,
                                                                ),
                                                            textAlign:
                                                                TextAlign
                                                                    .center,
                                                          ),
                                                          const SizedBox(
                                                            height: 16,
                                                          ),
                                                          Text(
                                                            offre.description,
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 14,
                                                                  color:
                                                                      Colors
                                                                          .black,
                                                                ),
                                                            textAlign:
                                                                TextAlign
                                                                    .center,
                                                          ),
                                                          const SizedBox(
                                                            height: 16,
                                                          ),
                                                          const Text(
                                                            'Avantages :',
                                                            style: TextStyle(
                                                              fontSize: 14,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  Colors
                                                                      .black54,
                                                            ),
                                                            textAlign:
                                                                TextAlign
                                                                    .center,
                                                          ),
                                                          const SizedBox(
                                                            height: 8,
                                                          ),
                                                          Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children:
                                                                avantagesToDisplay.map((
                                                                  avantage,
                                                                ) {
                                                                  return Padding(
                                                                    padding:
                                                                        const EdgeInsets.only(
                                                                          bottom:
                                                                              4,
                                                                        ),
                                                                    child: Text(
                                                                      '. ${_capitalizeSentence(avantage)}',
                                                                      style: const TextStyle(
                                                                        fontSize:
                                                                            14,
                                                                        color:
                                                                            Colors.black54,
                                                                      ),
                                                                    ),
                                                                  );
                                                                }).toList(),
                                                          ),
                                                          const SizedBox(
                                                            height: 16,
                                                          ),
                                                          Container(
                                                            width:
                                                                double.infinity,
                                                            margin:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      20,
                                                                ),
                                                            child: ElevatedButton(
                                                              onPressed:
                                                                  _user == null
                                                                      ? null
                                                                      : () {
                                                                        _createCheckoutSession(
                                                                          offre
                                                                              .libelle
                                                                              .toLowerCase(),
                                                                          offre
                                                                              .id,
                                                                        );
                                                                      },
                                                              style: ElevatedButton.styleFrom(
                                                                foregroundColor:
                                                                    Colors.blue,
                                                                backgroundColor:
                                                                    Colors
                                                                        .white,
                                                                side: const BorderSide(
                                                                  color:
                                                                      Colors
                                                                          .blue,
                                                                  width: 1,
                                                                ),
                                                                shape: RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius.circular(
                                                                        20,
                                                                      ),
                                                                ),
                                                                padding:
                                                                    const EdgeInsets.symmetric(
                                                                      vertical:
                                                                          12,
                                                                    ),
                                                              ),
                                                              child: const Text(
                                                                'Payer maintenant',
                                                                style: TextStyle(
                                                                  color:
                                                                      Colors
                                                                          .blue,
                                                                  fontSize: 16,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                          if (_status != null)
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets.all(
                                                                    16.0,
                                                                  ),
                                                              child: Text(
                                                                _status!,
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 20),
                                                ],
                                              );
                                            }).toList(),
                                      );
                                    }
                                    return const Center(
                                      child: Text(
                                        "Aucun type d'abonnement disponible",
                                      ),
                                    );
                                  },
                                );
                              }
                              return const Center(
                                child: Text("Aucune offre disponible"),
                              );
                            },
                          ),
                          const Text(
                            'Paiement sécurisé par Stripe',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Voir les conditions générales',
                            style: TextStyle(fontSize: 12, color: Colors.blue),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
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
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: 'Accueil',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.search),
                  label: 'Recherche',
                ),
                BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Menu'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
