import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
import 'package:gestion_archive/presentation/pages/comptes_enfants/Depuis_dashboard/manuelement/edit_etudiant_page.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/drawer_widget.dart';

class DetailEtudiantPage extends StatefulWidget {
  final EtudiantEntity etudiant;
  final String uid;

  const DetailEtudiantPage({
    super.key,
    required this.etudiant,
    required this.uid,
  });

  @override
  State<DetailEtudiantPage> createState() => _DetailEtudiantPageState();
}

class _DetailEtudiantPageState extends State<DetailEtudiantPage>
    with SingleTickerProviderStateMixin {
  EtudiantEntity? etudiant;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late String? etudiantEmail;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _navigateToEditProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) =>
                EditEtudiantPage(etudiant: widget.etudiant, uid: widget.uid),
      ),
    );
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

  Future<void> _deleteEtudiant(String etudiantId) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Center(child: Text("Confirmer la suppression")),
            content: SizedBox(
              height: 100,
              child: const Center(
                child: Text(
                  "Êtes-vous sûr de vouloir supprimer cet étudiant ?",
                ),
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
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
        backgroundColor: Colors.blue,
        body: FutureBuilder<EtudiantEntity?>(
          future: context.read<EtudiantCubit>().getEtudiantById(
            widget.etudiant.id!,
          ),
          builder: (context, snapshot) {
            if (snapshot.hasError || snapshot.data == null) {
              return const Center(
                child: Text(
                  "Erreur lors du chargement du profil",
                  style: TextStyle(color: Colors.white),
                ),
              );
            } else {
              final etudiant = snapshot.data!;
              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: screenHeight * 0.25,
                    floating: false,
                    pinned: true,
                    leading: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back,
                        color: AppColors.backgroundColor,
                      ),
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.blue, Colors.blueAccent],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: screenWidth * 0.12,
                              backgroundColor: Colors.white,
                              child:
                                  etudiant.photo != null
                                      ? CircleAvatar(
                                        radius: screenWidth * 0.115,
                                        backgroundImage: NetworkImage(
                                          etudiant.photo!,
                                        ),
                                      )
                                      : CircleAvatar(
                                        radius: screenWidth * 0.115,
                                        backgroundColor: Colors.grey.shade200,
                                        child: Icon(
                                          Icons.person,
                                          size: screenWidth * 0.1,
                                          color: Colors.black,
                                        ),
                                      ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "${etudiant.lastName ?? ''} ${etudiant.firstName ?? ''} "
                                  .trim(),
                              style: TextStyle(
                                fontSize: screenWidth * 0.06,
                                fontWeight: FontWeight.bold,
                                color: AppColors.backgroundColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    backgroundColor: Colors.blue,
                    elevation: 0,
                  ),
                  SliverToBoxAdapter(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(30),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Informations du profil',
                            style: TextStyle(
                              fontSize: screenWidth * 0.05,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Card(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildProfileRow(
                                    icon: Icons.person,
                                    label: "Prénom et Nom",
                                    value:
                                        "${etudiant.firstName ?? ''} ${etudiant.lastName ?? ''}"
                                            .trim(),
                                  ),
                                  _buildProfileRow(
                                    icon: Icons.account_circle,
                                    label: "Nom d'utilisateur",
                                    value: etudiant.username ?? "Non défini",
                                  ),
                                  _buildProfileRow(
                                    icon: Icons.email,
                                    label: "Email",
                                    value: /* etudiant.email ??  */
                                        "Non défini",
                                  ),
                                  _buildProfileRow(
                                    icon: Icons.phone,
                                    label: "Téléphone",
                                    value: etudiant.phone ?? "Non défini",
                                  ),
                                  _buildProfileRow(
                                    icon: Icons.cake,
                                    label: "Date de naissance",
                                    value: etudiant.birthDate ?? "Non défini",
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [const SizedBox(height: 80)],
                          ),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }
          },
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
            items: [
              BottomNavigationBarItem(
                icon: Icon(
                  _selectedIndex == 0 ? Icons.home_filled : Icons.home_outlined,
                ),
                label: 'Accueil',
              ),
              BottomNavigationBarItem(
                icon: Icon(
                  _selectedIndex == 1 ? Icons.search : Icons.search_outlined,
                ),
                label: 'Recherche',
              ),
              BottomNavigationBarItem(
                icon: Icon(
                  _selectedIndex == 2 ? Icons.menu : Icons.menu_outlined,
                ),
                label: 'Menu',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(color: Colors.black54, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      onTapDown: (_) => _animationController.forward(),
      onTapUp: (_) => _animationController.reverse(),
      onTapCancel: () => _animationController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Card(
          color: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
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
