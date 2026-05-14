import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gestion_archive/core/utils.dart';
import 'package:gestion_archive/domain/entities/user_entity.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/credential/credential_cubit.dart';
import 'package:gestion_archive/presentation/pages/comptes_enfants/avant_dashboard/comptes_page.dart';
import 'package:gestion_archive/presentation/pages/forgot_password/forgot_password_page.dart';
import 'package:gestion_archive/core/errors.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/complete_profile_page.dart';
import 'package:gestion_archive/presentation/pages/signup/signup_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_text_field.dart';
import 'package:gestion_archive/presentation/widgets/error_text_widget.dart';
import 'package:gestion_archive/presentation/widgets/social_button_widget.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _emailError = false;
  bool _passwordError = false;
  final bool _isPasswordObscured = true;

  String? _emailErrorMessage;
  String? _passwordErrorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _resendField() {
    _emailController.clear();
    _passwordController.clear();
  }

  Future<void> _submitLogin() async {
  setState(() {
    _emailError = false;
    _passwordError = false;

    _emailErrorMessage = null;
    _passwordErrorMessage = null;
  });

  // Validation de l'email
  final emailValidationResult = validateEmail(_emailController.text);
  setState(() {
    _emailError = !emailValidationResult.$1;
    _emailErrorMessage = emailValidationResult.$2;
  });

  // Validation du mot de passe
  final passwordValidationResult = validatePassword(_passwordController.text);
  setState(() {
    _passwordError = !passwordValidationResult.$1;
    _passwordErrorMessage = passwordValidationResult.$2;
  });

  if (!(_emailError || _passwordError)) {
    BlocProvider.of<CredentialCubit>(context).signInSubmit(
      user: UserEntity(
        email: _emailController.text,
        password: _passwordController.text,
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MultiBlocListener(
        listeners: [
          BlocListener<CredentialCubit, CredentialState>(
            listener: (context, credentialState) {
              if (credentialState is CredentialSuccess) {
                BlocProvider.of<AuthCubit>(context).loggedIn();
              }
              if (credentialState is CredentialFailure) {
                String errorMsg = "Erreur de connexion";
                if (credentialState.error?.contains(
                      "Veuillez d'abord activer votre compte",
                    ) ??
                    false) {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Text("Compte non activé"),
                        content: Text(
                          "Veuillez d'abord activer votre compte via l'email envoyé à ${_emailController.text}. Vérifiez votre boîte de réception (et vos spams).",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _resendField();
                            },
                            child: Text("OK"),
                          ),
                        ],
                      );
                    },
                  );
                } else if (credentialState.error?.contains("user-not-found") ??
                    false) {
                  errorMsg = "Utilisateur non trouvé";
                  setState(() {
                    _emailError = true;
                    _emailErrorMessage = errorMsg;
                  });
                } else if (credentialState.error?.contains("wrong-password") ??
                    false) {
                  setState(() {
                    _emailError = true;
                    _emailErrorMessage = errorMsg;
                  });
                } else {
                  errorMsg = credentialState.error ?? "Erreur inconnue";
                }
                showErrorSnackBar(context, errorMsg);
              }
            },
          ),
          BlocListener<AuthCubit, AuthState>(
            listener: (context, authState) {
              final credentialState =
                  BlocProvider.of<CredentialCubit>(context).state;
              if (credentialState is CredentialSuccess &&
                  credentialState.uid != null &&
                  credentialState.hasStudents != null) {
                if (credentialState.hasStudents!) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => Dashboard(uid: credentialState.uid!),
                    ),
                  );
                } else {
                  if (authState is AuthenticatedState) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => ComptesPage(uid: credentialState.uid!),
                      ),
                    );
                  } else if (authState is ProfileCompletionRequiredState) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) =>
                                CompleteProfilePage(uid: credentialState.uid!),
                      ),
                    );
                  }
                }
              }
            },
          ),
        ],
        child: BlocBuilder<CredentialCubit, CredentialState>(
          builder: (context, credentialState) {
            /* if (credentialState is CredentialLoading) {
              return Center(child: CircularProgressIndicator());
            } */
            return _bodyWidget();
          },
        ),
      ),
    );
  }

  _bodyWidget() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset('assets/images/login.jpg', width: 140, height: 140),
              Text("Connexion", style: AppTextStyles.titleLarge),
              SizedBox(height: 5),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(
                    key: ValueKey("password_$_isPasswordObscured"),
                    label: "Mot de passe",
                    controller: _passwordController,
                    obscureText: true,
                    prefixIcon: Icons.lock,
                    suffixIcon: Icons.shop,
                    hasError: _passwordError,
                  ),
                  ErrorTextWidget(
                    hasError: _passwordError,
                    message: _passwordErrorMessage,
                  ),
                ],
              ),
              SizedBox(height: 5),
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: () {
                    _resendField();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ForgotPasswordPage(),
                      ),
                    );
                  },
                  child: Text(
                    "Mot de passe oublié ?",
                    style: TextStyle(
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.red,
                      fontSize: 12,
                      color: AppColors.textRed,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              MyButton(
                widthValue: 390,
                heightValue: 45,
                text: "Se connecter",
                onPressed: () {
                  _submitLogin();
                },
                customBackgroundColor: AppColors.primaryColor,
              ),
              SizedBox(height: 10),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Vous n'avez pas de compte ?"),
                    SizedBox(width: 5),
                    InkWell(
                      onTap: () {
                        _resendField();
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SignupPage()),
                        );
                      },
                      child: Text(
                        "Inscription",
                        style: TextStyle(color: Colors.lightGreen),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  const Expanded(
                    child: Divider(thickness: 1, color: Colors.black),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text("Ou", style: TextStyle(color: Colors.black)),
                  ),
                  const Expanded(
                    child: Divider(thickness: 1, color: Colors.black),
                  ),
                ],
              ),
              SizedBox(height: 10),
              SocialButtonWidget(
                icon: FontAwesomeIcons.google,
                text: "Se connecter avec Google",
                color: Colors.white,
                textColor: Color(0xFFE98E77),
                iconColor: Color(0xFFE98E77),
                onPressed: () {
                  BlocProvider.of<CredentialCubit>(context).signInWithGoogle();
                },
              ),
              SizedBox(height: 10),
              /* SocialButtonWidget(
                icon: FontAwesomeIcons.facebook,
                text: "Se connecter avec Facebook",
                color: Colors.white,
                textColor: Color(0xFF52BBF3),
                iconColor: Color(0xFF52BBF3),
                onPressed: onFacebookSignIn,
              ), */
            ],
          ),
        ),
      ),
    );
  }

  void onFacebookSignIn() {}
}
