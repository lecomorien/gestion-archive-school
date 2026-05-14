import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/credential/credential_cubit.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
import 'package:gestion_archive/presentation/pages/comptes_enfants/Depuis_dashboard/manuelement/liste_enfant_page.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_text_field.dart';
import 'package:gestion_archive/presentation/widgets/drawer_widget.dart';
import 'package:gestion_archive/presentation/widgets/error_text_widget.dart';
import 'package:uuid/uuid.dart';

class AjoutEnfantPage extends StatefulWidget {
  final String uid;
  const AjoutEnfantPage({super.key, required this.uid});

  @override
  State<AjoutEnfantPage> createState() => _AjoutEnfantPageState();
}

class _AjoutEnfantPageState extends State<AjoutEnfantPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  bool _emailError = false;
  bool _lastNameError = false;
  bool _nameError = false;

  String? _emailErrorMessage;
  String? _lastNameErrorMessage;
  String? _nameErrorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _lastNameController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _resetFields() {
    _emailController.clear();
    _nameController.clear();
    setState(() {
      _emailError = false;
      _nameError = false;
      _emailErrorMessage = null;
      _nameErrorMessage = null;
    });
  }

  Future<void> _submitEtudiant({bool navigateToList = false}) async {
    setState(() {
      _emailError = false;
      _nameError = false;
      _emailErrorMessage = null;
      _nameErrorMessage = null;
    });

    // Validation du nom
    final nameValidationResult = validateTextField(
      _nameController.text,
      "Prénom",
    );
    if (!nameValidationResult.$1) {
      setState(() {
        _nameError = true;
        _nameErrorMessage = nameValidationResult.$2;
      });
      Fluttertoast.showToast(
        msg: nameValidationResult.$2!,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }

    final user = await BlocProvider.of<CredentialCubit>(
      context,
    ).getUserById(widget.uid);
    if (user == null) {
      Fluttertoast.showToast(
        msg: "Impossible de récupérer les informations de l'utilisateur",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }

    final lower_case_prenom = _nameController.text.toLowerCase();
    final existEtudiantQuery =
        await FirebaseFirestore.instance
            .collection("etudiants")
            .where("userId", isEqualTo: widget.uid)
            .where("firstName", isEqualTo: lower_case_prenom)
            .get();
    if (existEtudiantQuery.docs.isNotEmpty) {
      Fluttertoast.showToast(
        msg:
            "Un enfant avec ce prenom existe déjà pour ${user.lastName} ${user.firstName}",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }

    final etudiant = EtudiantEntity(
      id: const Uuid().v4(),
      email: _emailController.text,
      firstName: _nameController.text,
      lastName:
          _lastNameController.text.isNotEmpty
              ? _lastNameController.text
              : user.lastName,
      userId: widget.uid,
      active: true,
    );

    await BlocProvider.of<EtudiantCubit>(
      context,
    ).createEtudiantSubmit(etudiant: etudiant);

    if (navigateToList) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ListeEnfantPage(uid: widget.uid),
        ),
      );
    } else {
      _resetFields();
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
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => Dashboard(uid: widget.uid)),
          );
          break;
        case 1:
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => Dashboard(uid: widget.uid)),
          );
          break;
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
    child:  Scaffold(
        key: _scaffoldKey,
        drawer: CustomDrawerWidget(uid: widget.uid),
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              _resetFields();
              Navigator.pop(context);
            },
            icon: Icon(Icons.arrow_back, color: AppColors.backgroundColor),
          ),
          title: Text(
            "Ajouter un étudiant",
            style: TextStyle(fontSize: 22, color: AppColors.backgroundColor),
          ),
          centerTitle: true,
          backgroundColor: AppColors.primaryColor,
          elevation: 0,
        ),
        backgroundColor: Colors.blue,
        body: BlocConsumer<EtudiantCubit, EtudiantState>(
          listener: (context, state) {
            if (state is EtudiantSuccess) {
              Fluttertoast.showToast(
                msg: "Enfant ajouté avec succès !",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.CENTER,
                backgroundColor: Colors.green,
                textColor: Colors.white,
                fontSize: 16.0,
              );
            }
            if (state is EtudiantFailure) {
              Fluttertoast.showToast(
                msg: state.error ?? "Erreur lors de l'ajout de l'enfant",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.CENTER,
                backgroundColor: Colors.red,
                textColor: Colors.white,
                fontSize: 16.0,
              );
            }
          },
          builder: (context, credentialState) {
            /* if (credentialState is CredentialLoading) {
                return const Center(child: CircularProgressIndicator());
              } */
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
                children: [
                  const Text.rich(
                    TextSpan(
                      text: 'Ajouter un ',
                      style: TextStyle(fontSize: 20),
                      children: [
                        TextSpan(
                          text: 'enfant',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),

                  Expanded(child: _bodyWidget()),
                ],
              ),
            );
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

  Widget _bodyWidget() {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(height: 10),
          CustomTextField(
            label: "Prénom",
            controller: _nameController,
            prefixIcon: Icons.person,
            hasError: _nameError,
          ),
          ErrorTextWidget(hasError: _nameError, message: _nameErrorMessage),
          CustomTextField(
            label: "Nom",
            controller: _lastNameController,
            prefixIcon: Icons.person,
          ),
          CustomTextField(
            label: "Email",
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email,
            hasError: _emailError,
          ),
          ErrorTextWidget(hasError: _emailError, message: _emailErrorMessage),
          SizedBox(height: 20),
          MyButton(
            widthValue: 390,
            heightValue: 45,
            text: "Ajouter",
            textColor: Color(0xFF52BBF3),
            onPressed: () {
              _submitEtudiant(navigateToList: true);
            },
            borderColor: Color(0xFF52BBF3),
          ),
        ],
      ),
    );
  }

  (bool, String?) validateEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return (false, "Veuillez entrer un email valide");
    }
    return (true, null);
  }

  (bool, String?) validateTextField(String text, String fieldName) {
    if (text.isEmpty) {
      return (false, "Le $fieldName ne peut pas être vide");
    }
    if (text.length < 2) {
      return (false, "Le $fieldName doit contenir au moins 2 caractères");
    }
    return (true, null);
  }
}
