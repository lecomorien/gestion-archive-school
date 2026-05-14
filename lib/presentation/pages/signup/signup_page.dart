/* import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/credential/credential_cubit.dart';
import 'package:gestion_archive/presentation/cubit/role/role_cubit.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/pages/signup/terms_and_privacy_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_dropdown_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_text_field.dart';
import 'package:gestion_archive/core/errors.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/core/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gestion_archive/presentation/widgets/error_text_widget.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupViewState();
}

class _SignupViewState extends State<SignupPage> {
  /* final _formKey = GlobalKey<FormState>(); */

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isChecked = false;
  int? _selectedRoleId;

  bool _emailError = false;
  bool _nameError = false;
  bool _firstNameError = false;
  bool _passwordError = false;
  bool _confirmPasswordError = false;
  bool _roleError = false;
  bool _checkboxError = false;
  // ignore: unused_field
  bool _isPasswordObscured = true;
  // ignore: unused_field
  bool _isConfirmPasswordObscured = true;

  String? _emailErrorMessage;
  String? _nameErrorMessage;
  String? _firstNameErrorMessage;
  String? _passwordErrorMessage;
  String? _confirmPasswordErrorMessage;
  String? _roleErrorMessage;
  String? _checkboxErrorMessage;

  @override
  void initState() {
    super.initState();
    context.read<RoleCubit>().fetchRoles();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _firstNameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _resendField() {
    _emailController.clear();
    _passwordController.clear();
    _nameController.clear();
    _firstNameController.clear();
    _confirmPasswordController.clear();
    _isChecked = false;
    _checkboxError = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<CredentialCubit, CredentialState>(
        listener: (context, state) {
          if (state is CredentialSuccess) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text("Compte créé"),
                  content: Text(
                    "Un email d'activation a été envoyé à ${_emailController.text}. Veuillez vérifier votre boîte de réception (et vos spams) pour activer votre compte.",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => LoginPage()),
                        );
                      },
                      child: Text("OK"),
                    ),
                  ],
                );
              },
            );
          }
          if (state is CredentialFailure) {
            String errorMsg =
                state.error ?? "Erreur lors de la création du compte.";
            /* if (state.error?.contains("email-already-in-use") ??
                false) {
              /* errorMsg = "Cet email est déjà utilisé"; */
              setState(() {
                _emailError = true;
                /* _emailErrorMessage = errorMsg; */
              });
            } else  */
            if (state.error?.contains("invalid-email") ?? false) {
              errorMsg = "Email invalide";
              setState(() {
                _emailError = true;
                _emailErrorMessage = errorMsg;
              });
            } else if (state.error?.contains("weak-password") ?? false) {
              errorMsg = "Mot de passe trop faible";
              setState(() {
                _passwordError = true;
                _passwordErrorMessage = errorMsg;
              });
            } else {
              errorMsg = state.error ?? "Erreur inconnue";
            }
            showErrorSnackBar(context, errorMsg);
          }
        },
        builder: (context, credentialState) {
          /* if (credentialState is CredentialLoading) {
            return CircularProgressIndicator();
          } */
          if (credentialState is CredentialSuccess) {
            return BlocBuilder<AuthCubit, AuthState>(
              builder: (context, authState) {
                if (authState is AuthenticatedState) {
                  return Dashboard(uid: authState.uid);
                } else {
                  return _bodyWidget();
                }
              },
            );
          }
          return _bodyWidget();
        },
      ),
    );
  }

  _bodyWidget() {
    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              heightFactor: 2,
              child: Text(
                "Créer votre compte",
                style: AppTextStyles.titleLarge,
              ),
            ),
            const SizedBox(height: 5),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextField(
                        label: "Nom",
                        controller: _nameController,
                        keyboardType: TextInputType.text,
                        prefixIcon: Icons.person,
                        hasError: _nameError,
                      ),
                      ErrorTextWidget(
                        hasError: _nameError,
                        message: _nameErrorMessage,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextField(
                        label: "Prénom",
                        controller: _firstNameController,
                        keyboardType: TextInputType.text,
                        prefixIcon: Icons.person,
                        hasError: _firstNameError,
                      ),
                      ErrorTextWidget(
                        hasError: _firstNameError,
                        message: _firstNameErrorMessage,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextField(
                  label: "Mot de passe",
                  controller: _passwordController,
                  obscureText: true,
                  prefixIcon: Icons.lock,
                  hasError: _passwordError,
                  onObscureTextChanged: (newValue) {
                    setState(() {
                      _isPasswordObscured = newValue;
                    });
                  },
                ),
                ErrorTextWidget(
                  hasError: _passwordError,
                  message: _passwordErrorMessage,
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextField(
                  label: "Confirmer mot de passe",
                  controller: _confirmPasswordController,
                  obscureText: true,
                  prefixIcon: Icons.lock,
                  hasError: _confirmPasswordError,
                  onObscureTextChanged: (newValue) {
                    setState(() {
                      _isConfirmPasswordObscured = newValue;
                    });
                  },
                ),
                ErrorTextWidget(
                  hasError: _confirmPasswordError,
                  message: _confirmPasswordErrorMessage,
                ),
              ],
            ),
            const SizedBox(height: 5),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder<RoleCubit, RoleState>(
                  builder: (context, state) {
                    if (state is RoleLoading) {
                      return CustomDropdownWidget<int>(
                        value: null,
                        items: [],
                        onChanged: (value) {},
                        isLoading: true,
                      );
                    } else if (state is RoleLoaded) {
                      return CustomDropdownWidget<int>(
                        value: _selectedRoleId,
                        items:
                            state.roles
                                .map((role) => int.parse(role.id))
                                .toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedRoleId = value;
                            _roleError = false;
                            _roleErrorMessage = null;
                          });
                        },
                        displayValue: (value) {
                          final role = state.roles.firstWhere(
                            (r) => int.parse(r.id) == value,
                            orElse: () => state.roles.first,
                          );
                          return role.label;
                        },
                        /* labelText: 'Roles', */
                        borderColor:
                            _roleError
                                ? AppColors.textRed
                                : AppColors.textBlack,
                      );
                    } else if (state is RoleError) {
                      return CustomDropdownWidget<int>(
                        value: null,
                        items: [],
                        onChanged: (value) {},
                        errorMessage:
                            "Erreur lors du chargement des rôles : ${state.message}",
                        borderColor: AppColors.textRed,
                      );
                    } else {
                      return CustomDropdownWidget<int>(
                        value: null,
                        items: [],
                        onChanged: (value) {},
                        labelText: 'État initial, chargement des rôles...',
                      );
                    }
                  },
                ),
                ErrorTextWidget(
                  hasError: _roleError,
                  message: _roleErrorMessage,
                ),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                StatefulBuilder(
                  builder: (context, setState) {
                    return Checkbox(
                      value: _isChecked,
                      onChanged: (bool? value) {
                        setState(() {
                          _isChecked = value ?? false;
                          _checkboxError = false;
                        });
                      },
                      activeColor: AppColors.primaryColor,
                      checkColor: Colors.white,
                    );
                  },
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 4.0,
                        runSpacing: 4.0,
                        children: [
                          const Text(
                            "J'accepte ",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                          InkWell(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => TermsAndPrivacyPage(
                                        onDecisionMade: (decision) {
                                          setState(() {
                                            _isChecked = decision;
                                            _checkboxError = !decision;
                                            _checkboxErrorMessage =
                                                !decision
                                                    ? "Vous devez accepter les conditions pour continuer."
                                                    : null;
                                          });
                                        },
                                      ),
                                ),
                              );
                            },
                            child: Text(
                              "les conditions générales et la politique de confidentialité",
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textGrey,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                          const Text(
                            ".",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ErrorTextWidget(
              hasError: _checkboxError,
              message: _checkboxErrorMessage,
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MyButton(
                  widthValue: 150,
                  heightValue: 45,
                  text: "Annuler",
                  onPressed: () {
                    _resendField();
                    Navigator.pop(context);
                  },
                  customBackgroundColor: AppColors.textRed,
                ),
                MyButton(
                  widthValue: 150,
                  heightValue: 45,
                  text: "Créer",
                  onPressed: () async {
                    if (!_isChecked) {
                      Fluttertoast.showToast(
                        msg: "Vous devez accepter les conditions générales.",
                        toastLength: Toast.LENGTH_SHORT,
                        gravity: ToastGravity.CENTER,
                        timeInSecForIosWeb: 3,
                        backgroundColor: Colors.red,
                        textColor: Colors.white,
                        fontSize: 16.0,
                      );
                      return;
                    }

                    await _submitSignUp();
                  },
                  customBackgroundColor: AppColors.primaryColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  _submitSignUp() {
    setState(() {
      _emailError = false;
      _nameError = false;
      _firstNameError = false;
      _passwordError = false;
      _confirmPasswordError = false;
      _roleError = false;
      _checkboxError = false;

      _emailErrorMessage = null;
      _nameErrorMessage = null;
      _firstNameErrorMessage = null;
      _passwordErrorMessage = null;
      _confirmPasswordErrorMessage = null;
      _roleErrorMessage = null;
      _checkboxErrorMessage = null;
    });

    // Validation de l'email
    final emailValidationResult = validateEmail(_emailController.text);
    setState(() {
      _emailError = !emailValidationResult.$1;
      _emailErrorMessage = emailValidationResult.$2;
    });

    // Validation du nom
    final nameValidationResult = validateTextField(_nameController.text, "Nom");
    setState(() {
      _nameError = !nameValidationResult.$1;
      _nameErrorMessage = nameValidationResult.$2;
    });

    // Validation du prénom
    final firstNameValidationResult = validateTextField(
      _firstNameController.text,
      "Prénom",
    );
    setState(() {
      _firstNameError = !firstNameValidationResult.$1;
      _firstNameErrorMessage = firstNameValidationResult.$2;
    });

    // Validation du mot de passe
    final passwordValidationResult = validatePassword(_passwordController.text);
    setState(() {
      _passwordError = !passwordValidationResult.$1;
      _passwordErrorMessage = passwordValidationResult.$2;
    });

    // Validation de la correspondance des mots de passe
    final passwordMatchValidationResult = validatePasswordMatch(
      _passwordController.text,
      _confirmPasswordController.text,
    );
    setState(() {
      _passwordError = !passwordMatchValidationResult.$1;
      _passwordErrorMessage = passwordMatchValidationResult.$2;
      _confirmPasswordError = !passwordMatchValidationResult.$1;
      _confirmPasswordErrorMessage = passwordMatchValidationResult.$2;
    });

    // Validation du rôle
    final roleValidationResult = validateRole(_selectedRoleId);
    setState(() {
      _roleError = !roleValidationResult.$1;
      _roleErrorMessage = roleValidationResult.$2;
    });

    // Validation de la case à cocher
    final checkboxValidationResult = validateCheckbox(_isChecked);
    setState(() {
      _checkboxError = !checkboxValidationResult.$1;
      _checkboxErrorMessage = checkboxValidationResult.$2;
    });

    if (!(_emailError ||
        _nameError ||
        _firstNameError ||
        _passwordError ||
        _confirmPasswordError ||
        _roleError ||
        _checkboxError)) {
      BlocProvider.of<CredentialCubit>(context).signUpSubmit(
        user: UserEntity(
          email: _emailController.text,
          lastName: _nameController.text,
          firstName: _firstNameController.text,
          password: _passwordController.text,
          roleId: _selectedRoleId,
        ),
        isGoogleSignIn: false,
      );
    }
  }
}
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/credential/credential_cubit.dart';
import 'package:gestion_archive/presentation/cubit/role/role_cubit.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/pages/signup/terms_and_privacy_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_dropdown_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_text_field.dart';
import 'package:gestion_archive/core/errors.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/core/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gestion_archive/presentation/widgets/error_text_widget.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupViewState();
}

class _SignupViewState extends State<SignupPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isChecked = false;
  int? _selectedRoleId;

  bool _emailError = false;
  bool _nameError = false;
  bool _firstNameError = false;
  bool _passwordError = false;
  bool _confirmPasswordError = false;
  bool _roleError = false;
  bool _checkboxError = false;

  String? _emailErrorMessage;
  String? _nameErrorMessage;
  String? _firstNameErrorMessage;
  String? _passwordErrorMessage;
  String? _confirmPasswordErrorMessage;
  String? _roleErrorMessage;
  String? _checkboxErrorMessage;

  @override
  void initState() {
    super.initState();
    context.read<RoleCubit>().fetchRoles();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _firstNameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _resendField() {
    _emailController.clear();
    _passwordController.clear();
    _nameController.clear();
    _firstNameController.clear();
    _confirmPasswordController.clear();
    _isChecked = false;
    _checkboxError = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<CredentialCubit, CredentialState>(
        listener: (context, state) {
          if (state is CredentialSuccess) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text("Compte créé"),
                  content: Text(
                    "Un email d'activation a été envoyé à ${_emailController.text}. Veuillez vérifier votre boîte de réception (et vos spams) pour activer votre compte.",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => LoginPage()),
                        );
                      },
                      child: Text("OK"),
                    ),
                  ],
                );
              },
            );
          }
          if (state is CredentialFailure) {
            String errorMsg = state.error ?? "Erreur lors de la création du compte.";
            if (state.error?.contains("invalid-email") ?? false) {
              errorMsg = "Email invalide";
              setState(() {
                _emailError = true;
                _emailErrorMessage = errorMsg;
              });
            } else if (state.error?.contains("weak-password") ?? false) {
              errorMsg = "Mot de passe trop faible";
              setState(() {
                _passwordError = true;
                _passwordErrorMessage = errorMsg;
              });
            } else {
              errorMsg = state.error ?? "Erreur inconnue";
            }
            showErrorSnackBar(context, errorMsg);
          }
        },
        builder: (context, credentialState) {
          if (credentialState is CredentialSuccess) {
            return BlocBuilder<AuthCubit, AuthState>(
              builder: (context, authState) {
                if (authState is AuthenticatedState) {
                  return Dashboard(uid: authState.uid);
                } else {
                  return _bodyWidget();
                }
              },
            );
          }
          return _bodyWidget();
        },
      ),
    );
  }

  Widget _bodyWidget() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = MediaQuery.of(context).size.width;
        double padding = screenWidth * 0.05; // 5% of screen width
        double buttonWidth = screenWidth * 0.4; // 40% of screen width

        return SingleChildScrollView(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: padding, vertical: 40.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      "Créer votre compte",
                      style: AppTextStyles.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 20),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomTextField(
                              label: "Nom",
                              controller: _nameController,
                              keyboardType: TextInputType.text,
                              prefixIcon: Icons.person,
                              hasError: _nameError,
                            ),
                            ErrorTextWidget(
                              hasError: _nameError,
                              message: _nameErrorMessage,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomTextField(
                              label: "Prénom",
                              controller: _firstNameController,
                              keyboardType: TextInputType.text,
                              prefixIcon: Icons.person,
                              hasError: _firstNameError,
                            ),
                            ErrorTextWidget(
                              hasError: _firstNameError,
                              message: _firstNameErrorMessage,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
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
                  CustomTextField(
                    label: "Confirmer mot de passe",
                    controller: _confirmPasswordController,
                    obscureText: true,
                    prefixIcon: Icons.lock,
                    hasError: _confirmPasswordError,
                  ),
                  ErrorTextWidget(
                    hasError: _confirmPasswordError,
                    message: _confirmPasswordErrorMessage,
                  ),
                  const SizedBox(height: 20),
                  BlocBuilder<RoleCubit, RoleState>(
                    builder: (context, state) {
                      if (state is RoleLoading) {
                        return CustomDropdownWidget<int>(
                          value: null,
                          items: [],
                          onChanged: (value) {},
                          isLoading: true,
                        );
                      } else if (state is RoleLoaded) {
                        return CustomDropdownWidget<int>(
                          value: _selectedRoleId,
                          items: state.roles.map((role) => int.parse(role.id)).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedRoleId = value;
                              _roleError = false;
                              _roleErrorMessage = null;
                            });
                          },
                          displayValue: (value) {
                            final role = state.roles.firstWhere(
                              (r) => int.parse(r.id) == value,
                              orElse: () => state.roles.first,
                            );
                            return role.label;
                          },
                          borderColor: _roleError ? AppColors.textRed : AppColors.textBlack,
                        );
                      } else if (state is RoleError) {
                        return CustomDropdownWidget<int>(
                          value: null,
                          items: [],
                          onChanged: (value) {},
                          errorMessage: "Erreur lors du chargement des rôles : ${state.message}",
                          borderColor: AppColors.textRed,
                        );
                      } else {
                        return CustomDropdownWidget<int>(
                          value: null,
                          items: [],
                          onChanged: (value) {},
                          labelText: 'État initial, chargement des rôles...',
                        );
                      }
                    },
                  ),
                  ErrorTextWidget(
                    hasError: _roleError,
                    message: _roleErrorMessage,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      StatefulBuilder(
                        builder: (context, setState) {
                          return Checkbox(
                            value: _isChecked,
                            onChanged: (bool? value) {
                              setState(() {
                                _isChecked = value ?? false;
                                _checkboxError = false;
                              });
                            },
                            activeColor: AppColors.primaryColor,
                            checkColor: Colors.white,
                          );
                        },
                      ),
                      Expanded(
                        child: Wrap(
                          spacing: 4.0,
                          runSpacing: 4.0,
                          children: [
                            const Text(
                              "J'accepte ",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            InkWell(
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => TermsAndPrivacyPage(
                                      onDecisionMade: (decision) {
                                        setState(() {
                                          _isChecked = decision;
                                          _checkboxError = !decision;
                                          _checkboxErrorMessage = !decision
                                              ? "Vous devez accepter les conditions pour continuer."
                                              : null;
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                              child: Text(
                                "les conditions générales et la politique de confidentialité",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textGrey,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                            const Text(
                              ".",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  ErrorTextWidget(
                    hasError: _checkboxError,
                    message: _checkboxErrorMessage,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MyButton(
                        widthValue: buttonWidth,
                        heightValue: 45,
                        text: "Annuler",
                        onPressed: () {
                          _resendField();
                          Navigator.pop(context);
                        },
                        customBackgroundColor: AppColors.textRed,
                      ),
                      MyButton(
                        widthValue: buttonWidth,
                        heightValue: 45,
                        text: "Créer",
                        onPressed: () async {
                          if (!_isChecked) {
                            Fluttertoast.showToast(
                              msg: "Vous devez accepter les conditions générales.",
                              toastLength: Toast.LENGTH_SHORT,
                              gravity: ToastGravity.CENTER,
                              timeInSecForIosWeb: 3,
                              backgroundColor: Colors.red,
                              textColor: Colors.white,
                              fontSize: 16.0,
                            );
                            return;
                          }
                          await _submitSignUp();
                        },
                        customBackgroundColor: AppColors.primaryColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  _submitSignUp() {
    setState(() {
      _emailError = false;
      _nameError = false;
      _firstNameError = false;
      _passwordError = false;
      _confirmPasswordError = false;
      _roleError = false;
      _checkboxError = false;

      _emailErrorMessage = null;
      _nameErrorMessage = null;
      _firstNameErrorMessage = null;
      _passwordErrorMessage = null;
      _confirmPasswordErrorMessage = null;
      _roleErrorMessage = null;
      _checkboxErrorMessage = null;
    });

    final emailValidationResult = validateEmail(_emailController.text);
    setState(() {
      _emailError = !emailValidationResult.$1;
      _emailErrorMessage = emailValidationResult.$2;
    });

    final nameValidationResult = validateTextField(_nameController.text, "Nom");
    setState(() {
      _nameError = !nameValidationResult.$1;
      _nameErrorMessage = nameValidationResult.$2;
    });

    final firstNameValidationResult = validateTextField(_firstNameController.text, "Prénom");
    setState(() {
      _firstNameError = !firstNameValidationResult.$1;
      _firstNameErrorMessage = firstNameValidationResult.$2;
    });

    final passwordValidationResult = validatePassword(_passwordController.text);
    setState(() {
      _passwordError = !passwordValidationResult.$1;
      _passwordErrorMessage = passwordValidationResult.$2;
    });

    final passwordMatchValidationResult = validatePasswordMatch(
      _passwordController.text,
      _confirmPasswordController.text,
    );
    setState(() {
      _passwordError = !passwordMatchValidationResult.$1;
      _passwordErrorMessage = passwordMatchValidationResult.$2;
      _confirmPasswordError = !passwordMatchValidationResult.$1;
      _confirmPasswordErrorMessage = passwordMatchValidationResult.$2;
    });

    final roleValidationResult = validateRole(_selectedRoleId);
    setState(() {
      _roleError = !roleValidationResult.$1;
      _roleErrorMessage = roleValidationResult.$2;
    });

    final checkboxValidationResult = validateCheckbox(_isChecked);
    setState(() {
      _checkboxError = !checkboxValidationResult.$1;
      _checkboxErrorMessage = checkboxValidationResult.$2;
    });

    if (!(_emailError || _nameError || _firstNameError || _passwordError || _confirmPasswordError || _roleError || _checkboxError)) {
      BlocProvider.of<CredentialCubit>(context).signUpSubmit(
        user: UserEntity(
          email: _emailController.text,
          lastName: _nameController.text,
          firstName: _firstNameController.text,
          password: _passwordController.text,
          roleId: _selectedRoleId,
        ),
        isGoogleSignIn: false,
      );
    }
  }
}