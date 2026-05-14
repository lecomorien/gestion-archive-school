import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/credential/credential_cubit.dart';
import 'package:gestion_archive/presentation/cubit/user/user_cubit.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/pages/profil/delete_profile_page.dart';
import 'package:gestion_archive/presentation/pages/profil/edit_profile_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/drawer_widget.dart';

class DisplayProfilePage extends StatefulWidget {
  final String uid;

  const DisplayProfilePage({super.key, required this.uid});

  @override
  State<DisplayProfilePage> createState() => _DisplayProfilePageState();
}

class _DisplayProfilePageState extends State<DisplayProfilePage>
    with SingleTickerProviderStateMixin {
  UserEntity? user;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late String? userEmmail;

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
    context.read<UserCubit>().getUserById(widget.uid).then((user) {
      setState(() {
        userEmmail = user?.email;
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _navigateToEditProfile() async {
    final updatedUser = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditProfilePage(uid: widget.uid)),
    );
    if (updatedUser != null && updatedUser is UserEntity) {
      setState(() {
        user = updatedUser;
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

  void _showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Center(child: const Text("Modification du mot de passe")),
          content: SizedBox(
            height: 100,
            child: Center(
              child: const Text(
                "Voulez-vous vraiment modifier votre mot de passe ?",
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
                  textColor: Colors.red,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  borderColor: Colors.red,
                ),
                MyButton(
                  widthValue: 120,
                  heightValue: 25,
                  text: "Confirmer",
                  textColor: Color(0xFF52BBF3),
                  onPressed: () async {
                    Navigator.pop(context);
                    await BlocProvider.of<CredentialCubit>(
                      context,
                    ).requestPasswordReset(userEmmail!);
                    _showEnvoiDialog();
                  },
                  borderColor: Color(0xFF52BBF3),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showEnvoiDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Center(child: const Text("Message")),
          content: SizedBox(
            height: 100,
            child: Center(
              child: const Text(
                "Nous vous avons envoyé un lien de modification de mot de passe, veuillez consulter votre boite mail.",
              ),
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.white,
          actions: [
            Center(
              child: MyButton(
                widthValue: 120,
                heightValue: 25,
                text: "OK",
                textColor: Colors.white,
                onPressed: () {
                  Navigator.pop(context);
                },
                borderColor: Color(0xFF52BBF3),
                customBackgroundColor: Color(0xFF52BBF3),
              ),
            ),
          ],
        );
      },
    );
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
        body: FutureBuilder<UserEntity?>(
          future: context.read<UserCubit>().getUserById(widget.uid),
          builder: (context, snapshot) {
            /* if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              } else  */
            if (snapshot.hasError || snapshot.data == null) {
              return const Center(
                child: Text(
                  "Erreur lors du chargement du profil",
                  style: TextStyle(color: Colors.white),
                ),
              );
            } else {
              final user = snapshot.data!;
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
                                  user.photo != null
                                      ? CircleAvatar(
                                        radius: screenWidth * 0.115,
                                        backgroundImage: NetworkImage(
                                          user.photo!,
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
                            const SizedBox(height: 10),
                            Text(
                              "${user.firstName ?? ''} ${user.lastName ?? ''}"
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
                        vertical: 20,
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
                          const SizedBox(height: 16),
                          Card(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildProfileRow(
                                    icon: Icons.person,
                                    label: "Nom",
                                    value:
                                        "${user.lastName ?? ''} ${user.firstName ?? ''}"
                                            .trim(),
                                  ),
                                  _buildProfileRow(
                                    icon: Icons.account_circle,
                                    label: "Nom d'utilisateur",
                                    value: user.username ?? "Non défini",
                                  ),
                                  _buildProfileRow(
                                    icon: Icons.email,
                                    label: "Email",
                                    value: user.email ?? "Non défini",
                                  ),
                                  _buildProfileRow(
                                    icon: Icons.phone,
                                    label: "Téléphone",
                                    value: user.phone ?? "Non défini",
                                  ),
                                  _buildProfileRow(
                                    icon: Icons.cake,
                                    label: "Date de naissance",
                                    value: user.birthDate ?? "Non défini",
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildActionButton(
                                label: "Modifier",
                                icon: Icons.edit,
                                color: Colors.blue,
                                onTap: _navigateToEditProfile,
                              ),
                              _buildActionButton(
                                label: "Supprimer",
                                icon: Icons.delete,
                                color: Colors.red,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => DeleteProfilePage(
                                            uid: widget.uid,
                                          ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Card(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 2,
                            child: ListTile(
                              title: Center(
                                child: const Text("Modifier le mot de passe"),
                              ),
                              onTap: _showConfirmationDialog,
                            ),
                          ),
                          const SizedBox(height: 20),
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
                Icon(icon, color: Colors.white, size: 24),
                const SizedBox(width: 8),
                Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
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
