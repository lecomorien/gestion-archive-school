import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/presentation/cubit/credential/credential_cubit.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
import 'package:gestion_archive/presentation/pages/comptes_enfants/avant_dashboard/manuelement/liste_page.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_text_field.dart';
import 'package:gestion_archive/presentation/widgets/error_text_widget.dart';
import 'package:uuid/uuid.dart';

class AjoutPage extends StatefulWidget {
  final String uid;
  const AjoutPage({super.key, required this.uid});

  @override
  State<AjoutPage> createState() => _AjoutPageState();
}

class _AjoutPageState extends State<AjoutPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  bool _emailError = false;
  bool _firstNameError = false;
  /* bool _nameError = false; */

  String? _emailErrorMessage;
  String? _firstNameErrorMessage;
  /*  String? _nameErrorMessage; */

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
      _firstNameError = false;
      _emailErrorMessage = null;
      _firstNameErrorMessage = null;
    });
  }

  Future<void> _submitEtudiant({bool navigateToList = false}) async {
    setState(() {
      _emailError = false;
      _firstNameError = false;
      _emailErrorMessage = null;
      _firstNameErrorMessage = null;
    });

    // Validation du nom
    final firstNameValidationResult = validateTextField(
      _nameController.text,
      "Prénom",
    );
    if (!firstNameValidationResult.$1) {
      setState(() {
        _firstNameError = true;
        _firstNameErrorMessage = firstNameValidationResult.$2;
      });
      Fluttertoast.showToast(
        msg: firstNameValidationResult.$2!,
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

    final LowerCasePrenom = _nameController.text.toLowerCase();
    final existEtudiantQuery =
        await FirebaseFirestore.instance
            .collection("etudiants")
            .where("userId", isEqualTo: widget.uid)
            .where("firstName", isEqualTo: LowerCasePrenom)
            .get();
    if(existEtudiantQuery.docs.isNotEmpty){
      Fluttertoast.showToast(
        msg: "Un enfant avec ce prenom existe déjà pour ${user.lastName} ${user.firstName}",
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
      lastName: _lastNameController.text.isNotEmpty 
        ? _lastNameController.text : user.lastName,
      userId: widget.uid,
      active: true
    );

    await BlocProvider.of<EtudiantCubit>(
      context,
    ).createEtudiantSubmit(etudiant: etudiant);

    if (navigateToList) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ListePage(uid: widget.uid)),
      );
    } else {
      _resetFields();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            _resetFields();
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back, color: AppColors.textBlack),
        ),
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
      ),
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
              msg:
                  state.error ??
                  "Erreur lors de l'ajout de l'enfant",
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.CENTER,
              backgroundColor: Colors.red,
              textColor: Colors.white,
              fontSize: 16.0,
            );
          }
        },
        builder: (context, state) {
          /* if (state is CredentialLoading) {
            return const Center(child: CircularProgressIndicator());
          } */
          return _bodyWidget();
        },
      ),
    );
  }

  _bodyWidget() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      child: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              Text("Ajouter un enfant", style: AppTextStyles.titleLarge),
              SizedBox(height: 10),
              CustomTextField(
                label: "Prénom",
                controller: _nameController,
                prefixIcon: Icons.person,
                hasError: _firstNameError,
              ),
              ErrorTextWidget(
                hasError: _firstNameError,
                message: _firstNameErrorMessage,
              ),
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
              ErrorTextWidget(
                hasError: _emailError,
                message: _emailErrorMessage,
              ),
              SizedBox(height: 20),
              MyButton(
                widthValue: 390,
                heightValue: 45,
                text: "Ajouter un autre enfant",
                textColor: Color(0xFF52BBF3),
                onPressed: () {
                  _submitEtudiant();
                },
                borderColor: Color(0xFF52BBF3),
              ),
              SizedBox(height: 20),
              MyButton(
                widthValue: 390,
                heightValue: 45,
                text: "Ajouter et suivant",
                textColor: Color(0xFFE98E77),
                onPressed: () {
                  _submitEtudiant(navigateToList: true);
                },
                borderColor: Color(0xFFE98E77),
              ),
              /* MyButton(
                widthValue: 390,
                heightValue: 45,
                text: "Passer cette étape",
                textColor: Color(0xFFE98E77),
                onPressed: () {
                  Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => 
                          Dashboard(uid: widget.uid)) ,
                        );
                },
                borderColor: Color(0xFFE98E77),
              ), */
            ],
          ),
        ),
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
