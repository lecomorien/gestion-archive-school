import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/user/user_cubit.dart';
import 'package:gestion_archive/presentation/pages/abonnement/abonnement_page.dart';
import 'package:gestion_archive/presentation/pages/document_scolaire/liste_doc_page.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/dashboard_button_widget.dart';
import 'package:gestion_archive/presentation/widgets/drawer_widget.dart';

class Dashboard extends StatefulWidget {
  final String uid;
  const Dashboard({super.key, required this.uid});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with SingleTickerProviderStateMixin {
  UserEntity? _user;
  int? _daysRemaining; // Changed to minutes for consistency with 10-minute trial
  bool _isLoading = true;
  String? _errorMessage;
  DateTime? _trialStartDate;
  DateTime? _trialEndDate;
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    try {
      final userCubit = context.read<UserCubit>();
      _user = await userCubit.getUserById(widget.uid);
      if (_user == null) {
        setState(() {
          _errorMessage = "Utilisateur non trouvé.";
          _isLoading = false;
        });
        return;
      }

      // Fetch subscription data from Firestore
      final subscriptionSnapshot = await FirebaseFirestore.instance
          .collection('abonnements')
          .where('userId', isEqualTo: widget.uid)
          .where('status', whereIn: ['active', 'en_attente'])
          .limit(1)
          .get();

      if (subscriptionSnapshot.docs.isNotEmpty) {
        final subscriptionData = subscriptionSnapshot.docs.first.data();
        final isTrial = subscriptionData['isTrial'] as bool? ?? false;
        final trialStart = subscriptionData['trialStart'] as String?;
        final trialEnd = subscriptionData['trialEnd'] as String?;

        if (isTrial && trialStart != null && trialEnd != null) {
          try {
            _trialStartDate = DateTime.parse(trialStart);
            _trialEndDate = DateTime.parse(trialEnd);
            _calculateTrialMinutes();
          } catch (e) {
            setState(() {
              _errorMessage = "Erreur lors du parsing des dates de trial : $e";
            });
          }
        } else {
          // Active subscription, no trial
          setState(() {
            _trialStartDate = null;
            _trialEndDate = null;
            _daysRemaining = null;
          });
        }
      } else {
        // No subscription found, initialize trial
        final now = DateTime.now();
        final trialEnd = now.add(const Duration(minutes: 10));
        try {
          await FirebaseFirestore.instance.collection('abonnements').add({
            'id': FirebaseFirestore.instance.collection('abonnements').doc().id,
            'userId': widget.uid,
            'typeAbonnementId': '', // Placeholder, adjust as needed
            'offreId': '', // Placeholder, adjust as needed
            'dateDebut': now.toIso8601String(),
            'dateFin': trialEnd.toIso8601String(),
            'montant': 0.0,
            'status': 'en_attente',
            'subscriptionId': '',
            'createdAt': now.toIso8601String(),
            'isTrial': true,
            'trialStart': now.toIso8601String(),
            'trialEnd': trialEnd.toIso8601String(),
          });
          setState(() {
            _trialStartDate = now;
            _trialEndDate = trialEnd;
          });
          _calculateTrialMinutes();
        } catch (e) {
          setState(() {
            _errorMessage = "Erreur lors de l'initialisation du trial : $e";
          });
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Erreur lors du chargement des données : $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _calculateTrialMinutes() {
    if (_trialStartDate != null && _trialEndDate != null) {
      try {
        final now = DateTime.now();
        final difference = _trialEndDate!.difference(now).inMinutes;
        setState(() {
          _daysRemaining = difference > 0 ? difference : 0;
        });
      } catch (e) {
        setState(() {
          _errorMessage = "Erreur lors du calcul du trial : $e";
        });
      }
    } else {
      setState(() {
        _errorMessage = "Dates de trial non définies.";
      });
    }
  }

  void _navigateToSubscription() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AbonnementPage(uid: widget.uid)),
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
                    child: user.photo != null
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
            'Tableau de bord',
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
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _animation.value,
                      child: Transform.translate(
                        offset: Offset(0.0, (1 - _animation.value) * 50),
                        child: Container(
                          height: MediaQuery.of(context).size.height,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10.0,
                          ),
                          margin: const EdgeInsets.only(top: 10),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(30),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text.rich(
                                TextSpan(
                                  text: 'Bonjour, ',
                                  style: const TextStyle(fontSize: 20),
                                  children: [
                                    TextSpan(
                                      text: 'Mr/Mme ${_user?.firstName}' ?? 'Parent',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "Restez informé sur la scolarité de vos enfants.",
                              ),
                              const SizedBox(height: 5),
                              if (_errorMessage != null)
                                Text(
                                  _errorMessage!,
                                  style: const TextStyle(color: Colors.red),
                                ),
                              if (_errorMessage == null &&
                                  _user != null &&
                                  _daysRemaining != null &&
                                  _trialStartDate != null)
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.warning,
                                      color: Colors.red,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: RichText(
                                        text: TextSpan(
                                          style: const TextStyle(
                                            color: Colors.black,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: _daysRemaining! > 0
                                                  ? "Vous avez un trial de 10 minutes, il vous reste $_daysRemaining minute(s). Pensez à vous abonner afin que vous puissiez suivre la scolarité de vos enfants. "
                                                  : "Votre trial de 10 minutes est terminé. Abonnez-vous pour continuer à suivre la scolarité de vos enfants. ",
                                            ),
                                            TextSpan(
                                              text: "S’abonner",
                                              style: const TextStyle(
                                                color: Colors.red,
                                                decoration: TextDecoration.underline,
                                              ),
                                              recognizer: TapGestureRecognizer()
                                                ..onTap = _navigateToSubscription,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              const SizedBox(height: 5),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 20.0,
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        DashboardButton(
                                          icon: Icons.folder_zip,
                                          label: "Documents scolaire",
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => ListeDocPage(
                                                  uid: widget.uid,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 16),
                                        DashboardButton(
                                          icon: Icons.event_note,
                                          label: "Emploi du temps",
                                          onPressed: () {},
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        DashboardButton(
                                          icon: Icons.school,
                                          label: "Suivi scolaire",
                                          onPressed: () {},
                                        ),
                                        const SizedBox(width: 10),
                                        DashboardButton(
                                          icon: Icons.event,
                                          label: "Evénement",
                                          onPressed: () {},
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Informations utiles
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          "Informations utiles",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        DropdownButton<String>(
                                          value: null,
                                          hint: const Text(
                                            "Sélectionner enfant",
                                          ),
                                          items: <String>['Enfant 1', 'Enfant 2']
                                              .map<DropdownMenuItem<String>>((String value) {
                                            return DropdownMenuItem<String>(
                                              value: value,
                                              child: Text(value),
                                            );
                                          }).toList(),
                                          onChanged: (_) {},
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      "Prochain événement : Réunion parents-professeurs le 20/10",
                                    ),
                                    const SizedBox(height: 10),
                                    // Graphique animé avec fl_chart
                                    SizedBox(
                                      height: 150,
                                      child: BarChart(
                                        BarChartData(
                                          alignment: BarChartAlignment.spaceAround,
                                          maxY: 2.5,
                                          minY: 0,
                                          barTouchData: BarTouchData(
                                            enabled: true,
                                            touchTooltipData: BarTouchTooltipData(
                                              getTooltipItem: (
                                                group,
                                                groupIndex,
                                                rod,
                                                rodIndex,
                                              ) {
                                                return BarTooltipItem(
                                                  "${rod.toY.toStringAsFixed(1)}/20",
                                                  const TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          titlesData: FlTitlesData(
                                            show: true,
                                            bottomTitles: AxisTitles(
                                              sideTitles: SideTitles(
                                                showTitles: true,
                                                getTitlesWidget: (value, meta) {
                                                  const labels = [
                                                    "Maths",
                                                    "Français",
                                                    "Histoire",
                                                    "Sciences",
                                                    "Anglais",
                                                    "EPS",
                                                  ];
                                                  if (value.toInt() < labels.length) {
                                                    return SideTitleWidget(
                                                      meta: meta,
                                                      space: 8.0,
                                                      angle: 0.0,
                                                      child: Text(labels[value.toInt()]),
                                                    );
                                                  }
                                                  return const SizedBox.shrink();
                                                },
                                              ),
                                            ),
                                            leftTitles: AxisTitles(
                                              sideTitles: SideTitles(
                                                showTitles: true,
                                                reservedSize: 40,
                                                getTitlesWidget: (value, meta) {
                                                  return SideTitleWidget(
                                                    meta: meta,
                                                    space: 8.0,
                                                    angle: 0.0,
                                                    child: Text(
                                                      "${value.toStringAsFixed(1)}",
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                            topTitles: const AxisTitles(
                                              sideTitles: SideTitles(showTitles: false),
                                            ),
                                            rightTitles: const AxisTitles(
                                              sideTitles: SideTitles(showTitles: false),
                                            ),
                                          ),
                                          gridData: const FlGridData(show: false),
                                          borderData: FlBorderData(show: false),
                                          barGroups: [
                                            BarChartGroupData(
                                              x: 0,
                                              barRods: [
                                                BarChartRodData(
                                                  toY: 1.5,
                                                  color: const Color(0xFF2ecc71),
                                                  width: 20,
                                                  borderRadius: const BorderRadius.only(
                                                    topLeft: Radius.circular(6),
                                                    topRight: Radius.circular(6),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            BarChartGroupData(
                                              x: 1,
                                              barRods: [
                                                BarChartRodData(
                                                  toY: 1.0,
                                                  color: const Color(0xFF27ae60),
                                                  width: 20,
                                                  borderRadius: const BorderRadius.only(
                                                    topLeft: Radius.circular(6),
                                                    topRight: Radius.circular(6),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            BarChartGroupData(
                                              x: 2,
                                              barRods: [
                                                BarChartRodData(
                                                  toY: 0.5,
                                                  color: const Color(0xFF229954),
                                                  width: 20,
                                                  borderRadius: const BorderRadius.only(
                                                    topLeft: Radius.circular(6),
                                                    topRight: Radius.circular(6),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            BarChartGroupData(
                                              x: 3,
                                              barRods: [
                                                BarChartRodData(
                                                  toY: 2.0,
                                                  color: const Color(0xFF1d8348),
                                                  width: 20,
                                                  borderRadius: const BorderRadius.only(
                                                    topLeft: Radius.circular(6),
                                                    topRight: Radius.circular(6),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            BarChartGroupData(
                                              x: 4,
                                              barRods: [
                                                BarChartRodData(
                                                  toY: 1.7,
                                                  color: const Color(0xFF196f3d),
                                                  width: 20,
                                                  borderRadius: const BorderRadius.only(
                                                    topLeft: Radius.circular(6),
                                                    topRight: Radius.circular(6),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            BarChartGroupData(
                                              x: 5,
                                              barRods: [
                                                BarChartRodData(
                                                  toY: 1.3,
                                                  color: const Color(0xFF145a32),
                                                  width: 20,
                                                  borderRadius: const BorderRadius.only(
                                                    topLeft: Radius.circular(6),
                                                    topRight: Radius.circular(6),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  minimumSize: const Size(double.infinity, 50),
                                ),
                                child: const Text("Envoyer un message à l'école"),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}