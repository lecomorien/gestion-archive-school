import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/presentation/cubit/role/role_cubit.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_text_field.dart';
import 'package:gestion_archive/presentation/widgets/error_text_widget.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/core/utils.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/domain/usecases/user/complete_profile_usecase.dart';
import 'package:gestion_archive/presentation/pages/comptes_enfants/avant_dashboard/comptes_page.dart';

class CompleteProfilePage extends StatefulWidget {
  final String uid;

  const CompleteProfilePage({super.key, required this.uid});

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  /* final TextEditingController _passwordController = TextEditingController();
  bool _passwordError = false;
  String? _passwordErrorMessage; */
  int? _selectedRoleId;

  @override
  void dispose() {
    /* _passwordController.dispose(); */
    super.dispose();
  }

  Future<void> _submitProfile() async {
    setState(() {
     /*  _passwordError = false;
      _passwordErrorMessage = null; */
    });

    // Validation du mot de passe
    /* final passwordValidationResult = validatePassword(_passwordController.text);
    setState(() {
      _passwordError = !passwordValidationResult.$1;
      _passwordErrorMessage = passwordValidationResult.$2;
    });
    if (!passwordValidationResult.$1) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(passwordValidationResult.$2!)));
      return;
    } */

    // Validation du rôle
    if (_selectedRoleId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Veuillez sélectionner un rôle")));
      return;
    }

    final userEntity = UserEntity(
      id: widget.uid,
      email: '',
      password: '',
      firstName: '',
      lastName: '',
      roleId: _selectedRoleId,
    );

    try {
      final completeProfileUsecase = context.read<CompleteProfileUsecase>();
      await completeProfileUsecase(userEntity);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ComptesPage(uid: widget.uid)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors de la mise à jour du profil : $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Compléter votre profil"),
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 20),
              Text("Complétez votre profil", style: AppTextStyles.titleLarge),
              /* SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(
                    label: "Mot de passe",
                    controller: _passwordController,
                    obscureText: true,
                    prefixIcon: Icons.lock,
                    hasError: _passwordError,
                  ),
                  ErrorTextWidget(
                    hasError: _passwordError,
                    message: _passwordErrorMessage,
                  ),
                ],
              ), */
              SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BlocBuilder<RoleCubit, RoleState>(
                    builder: (context, roleState) {
                      /* if (roleState is RoleLoading) {
                      return CircularProgressIndicator();
                    } else  */
                      if (roleState is RoleLoaded) {
                        return DropdownButtonFormField<int>(
                          value: _selectedRoleId,
                          decoration: InputDecoration(
                            labelText: "Roles",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          items:
                              roleState.roles.map((role) {
                                return DropdownMenuItem<int>(
                                  value: int.parse(role.id),
                                  child: Text(role.label),
                                );
                              }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedRoleId = value;
                            });
                          },
                        );
                      } else {
                        return Text("Erreur lors du chargement des rôles.");
                      }
                    },
                  ),
                ],
              ),
              SizedBox(height: 20),
              MyButton(
                widthValue: 390,
                heightValue: 45,
                text: "Confirmer",
                onPressed: _submitProfile,
                customBackgroundColor: AppColors.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
