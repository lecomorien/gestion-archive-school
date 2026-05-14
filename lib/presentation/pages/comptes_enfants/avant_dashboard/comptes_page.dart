import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
import 'package:gestion_archive/presentation/cubit/user/user_cubit.dart';
import 'package:gestion_archive/presentation/pages/comptes_enfants/avant_dashboard/manuelement/ajout_page.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/comptes_drawer.dart';

class ComptesPage extends StatefulWidget {
  final String uid;
  const ComptesPage({super.key, required this.uid});

  @override
  State<ComptesPage> createState() => _ComptesPageState();
}

class _ComptesPageState extends State<ComptesPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<EtudiantCubit>().getEtudiants(widget.uid);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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
        drawer: ComptesDrawer(uid: widget.uid),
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
            'Bienvenue',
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
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0),
          child: SingleChildScrollView(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/choisir.jpg',
                    width: 140,
                    height: 140,
                  ),
                  Text(
                    "Ajouter le/les comptes via l'établissement",
                    style: AppTextStyles.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 10),
                  MyButton(
                    widthValue: 390,
                    heightValue: 50,
                    text: "École A",
                    textColor: AppColors.textBlack,
                    onPressed: () {
                      /* Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => SearchChildrenPage(
                                uid :widget.uid,
                                schoolName: 'École A',
                              ),
                        ),
                      ); */
                    },
                    borderColor: AppColors.textBlack,
                    url: 'assets/images/choisir.jpg',
                  ),
                  SizedBox(height: 10),
                  MyButton(
                    widthValue: 390,
                    heightValue: 45,
                    text: "Api 2",
                    textColor: AppColors.textBlack,
                    onPressed: () {},
                    borderColor: AppColors.textBlack,
                    url: 'assets/images/choisir.jpg',
                  ),
                  SizedBox(height: 10),
                  MyButton(
                    widthValue: 390,
                    heightValue: 45,
                    text: "Ap 3",
                    textColor: AppColors.textBlack,
                    onPressed: () {},
                    borderColor: AppColors.textBlack,
                    url: 'assets/images/choisir.jpg',
                  ),
                  SizedBox(height: 20),
                  BlocBuilder<EtudiantCubit, EtudiantState>(
                    builder: (context, state) {
                      bool hasStudents = false;
                      if (state is EtudiantLoaded) {
                        hasStudents = state.etudiants.isNotEmpty;
                      } else if (state is EtudiantFailure) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(state.error ?? 'Erreur inconnue'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }

                      return MyButton(
                        widthValue: 390,
                        heightValue: 45,
                        text: "Commencer",
                        onPressed:
                            hasStudents
                                ? () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) =>
                                              Dashboard(uid: widget.uid),
                                    ),
                                  );
                                }
                                : () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Veuillez ajouter au moins un étudiant pour commencer.',
                                      ),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                },
                        customBackgroundColor:
                            hasStudents ? Colors.blue : AppColors.textGrey,
                      );
                    },
                  ),
                  SizedBox(height: 20.0),
                  Align(
                    alignment: Alignment.center,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) =>
                                /* Dashboard(uid: widget.uid) */ AjoutPage(
                                  uid: widget.uid,
                                ),
                          ),
                        );
                      },
                      child: Text(
                        "Le faire manuellement",
                        style: TextStyle(
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.textBlack,
                          fontSize: 12,
                          color: AppColors.textBlack,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
