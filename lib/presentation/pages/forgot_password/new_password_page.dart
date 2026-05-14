import 'package:flutter/material.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/core/theme.dart';

class NewPasswordPage extends StatefulWidget {
  final String email;
  const NewPasswordPage({super.key, required this.email});

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  /* final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  } */

  /* Future<void> _updatePassword() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && user.email == widget.email) {
        await user.updatePassword(_passwordController.text);
      } else {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: widget.email);
        Fluttertoast.showToast(
          msg: "Utilisez le lien envoyé pour réinitialiser",
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Erreur lors de la mise à jour : $e.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  } */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textBlack),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Text("Nouveau mot de passe", style: AppTextStyles.titleLarge),
              SizedBox(height: 20),
              Text(
                "Un email avec un lien de réinitialisation vous a été envoyé. Suivez-le pour définir votre nouveau mot de passe.",
                style: AppTextStyles.bodyLarge,
              ),
              /* CustomTextField(
                label: "Mot de passe",
                controller: _passwordController,
                obscureText: true,
                prefixIcon: Icons.lock,
                validator: (value) {
                  if ((value ?? "").length < 8) {
                    return ErrorMessages.weakPassword;
                  }
                  return null;
                },
              ),
              CustomTextField(
                label: "Confirmer mot de passe",
                controller: _confirmPasswordController,
                obscureText: true,
                prefixIcon: Icons.lock,
                validator: (value) {
                  if (value != _passwordController) {
                    return "Les mots de passe ne correspondent pas.";
                  }
                  return null;
                },
              ), */
              const SizedBox(height: 20),
              MyButton(
                widthValue: 390,
                heightValue: 45,
                text: "Retour à la connexion",
                onPressed: () {
                  /* _submitNewPassword(); */
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => LoginPage()),
                  );
                },
                customBackgroundColor: AppColors.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /* _submitNewPassword() {
    if (_passwordController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: "Entrer votre mot de passe.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }
    if (_confirmPasswordController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: "Entrer votre mot de passe encore.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }

    if (_passwordController.text == _confirmPasswordController.text) {
    } else {
      Fluttertoast.showToast(
        msg: "les deux mots de passe doivent être identiques.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }

    _updatePassword();
  } */
}
