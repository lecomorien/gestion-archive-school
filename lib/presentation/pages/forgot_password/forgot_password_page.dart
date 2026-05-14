import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gestion_archive/presentation/cubit/credential/credential_cubit.dart';
import 'package:gestion_archive/presentation/pages/forgot_password/verify_code_page.dart';
import 'package:gestion_archive/presentation/utils/const.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_text_field.dart';
import 'package:gestion_archive/core/theme.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _resendField() {
    _emailController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textBlack),
          onPressed: () {
            _resendField();
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
      ),
      body: BlocConsumer<CredentialCubit, CredentialState>(
        listener: (context, state) {
          if (state is CredentialSuccessCode) {
            Fluttertoast.showToast(msg: "Email de réinitialisation envoyé");
            _resendField();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => VerifyCodePage(email: _emailController.text),
              ),
            );
          }
          if (state is CredentialFailure) {
            Fluttertoast.showToast(
              msg: "Erreur lors de l'envoi.",
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.CENTER,
              timeInSecForIosWeb: 1,
              backgroundColor: Colors.red,
              textColor: Colors.white,
              fontSize: 16.0,
            );
          }
        },
        builder: (context, state) {
          /* if (state is CredentialLoading) {
            return CircularProgressIndicator();
          } */
          return SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Text("Mot de passe oublié", style: AppTextStyles.titleLarge),
                  SizedBox(height: 20),
                  Text(
                    "Entrez votre email et ${AppConst.AppName} va vous envoyer un lien de réinitialisation.",
                    style: AppTextStyles.bodyLarge,
                  ),
                  CustomTextField(
                    label: 'Email',
                    controller: _emailController,
                    prefixIcon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  MyButton(
                    widthValue: 390,
                    heightValue: 45,
                    text: "Envoyer le code",
                    onPressed: () {
                      if (_emailController.text.isEmpty) {
                        Fluttertoast.showToast(
                          msg: "Veuillez entrer votre email.",
                          toastLength: Toast.LENGTH_SHORT,
                          gravity: ToastGravity.CENTER,
                          timeInSecForIosWeb: 1,
                          backgroundColor: Colors.red,
                          textColor: Colors.white,
                          fontSize: 16.0,
                        );
                        return;
                      }
                      BlocProvider.of<CredentialCubit>(
                        context,
                      ).requestPasswordReset(_emailController.text);
                      /* Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VerifyCodePage(),
                        ),
                      ); */
                    },
                    customBackgroundColor: AppColors.primaryColor,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
