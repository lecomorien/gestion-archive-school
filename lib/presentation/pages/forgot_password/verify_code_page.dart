import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gestion_archive/presentation/cubit/credential/credential_cubit.dart';
import 'package:gestion_archive/presentation/pages/forgot_password/new_password_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_text_field.dart';
import 'package:gestion_archive/core/theme.dart';

class VerifyCodePage extends StatefulWidget {
  final String email;
  const VerifyCodePage({super.key, required this.email});

  @override
  State<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends State<VerifyCodePage> {
  final TextEditingController _firstController = TextEditingController();
  final TextEditingController _secondController = TextEditingController();
  final TextEditingController _thirdController = TextEditingController();
  final TextEditingController _fourthController = TextEditingController();

  int _secondsRemaining = 60;
  Timer? _timer;
  bool _isTimeUp = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsRemaining = 60;
    _isTimeUp = false;
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        setState(() {
          _isTimeUp = true;
        });
        timer.cancel();
        Fluttertoast.showToast(
          msg: "Le code a expiré.",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.CENTER,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _firstController.dispose();
    _secondController.dispose();
    _thirdController.dispose();
    _fourthController.dispose();
    super.dispose();
  }

  Future<bool> _verifyCode(String inputCode) async {
    final doc =
        await FirebaseFirestore.instance
            .collection("reset_codes")
            .doc(widget.email)
            .get();
    if (doc.exists) {
      final data = doc.data()!;
      final storedCode = data["code"];
      final exipredAt = data["expiredAt"];
      if (DateTime.now().millisecondsSinceEpoch < exipredAt &&
          storedCode == inputCode) {
        return true;
      }
    }
    return false;
  }

  void _resendCode() {
    BlocProvider.of<CredentialCubit>(
      context,
    ).requestPasswordReset(widget.email);
    _startTimer();
    _firstController.clear();
    _secondController.clear();
    _thirdController.clear();
    _fourthController.clear();
  }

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
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Text("Mot de passe oublié", style: AppTextStyles.titleLarge),
            SizedBox(height: 20),
            Text(
              "Entrez le code (simulé localement pour test). Suivez le lien dans l’email pour réinitialiser.",
              style: AppTextStyles.bodyLarge,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomTextField(width: 50, controller: _firstController),
                CustomTextField(width: 50, controller: _secondController),
                CustomTextField(width: 50, controller: _thirdController),
                CustomTextField(width: 50, controller: _fourthController),
              ],
            ),
            SizedBox(height: 20),
            RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black),
                children: [
                  TextSpan(text: "Renvoyer le code dans "),
                  TextSpan(
                    text: "$_secondsRemaining ",
                    style: const TextStyle(
                      color: Colors.red,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  TextSpan(text: "secondes."),
                ],
              ),
            ),
            SizedBox(height: 30),
            MyButton(
              widthValue: 390,
              heightValue: 45,
              text: _isTimeUp ? "Renvoyer" : "Vérifier",
              onPressed: () async {
                if (_isTimeUp) {
                  _resendCode();
                  Fluttertoast.showToast(msg: "Email renvoyé");
                } else {
                  final inputCode =
                      _firstController.text +
                      _secondController.text +
                      _thirdController.text +
                      _fourthController.text;
                  if (inputCode.length != 4) {
                    Fluttertoast.showToast(
                      msg: "Entrez le code à 4 chiffres.",
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.CENTER,
                      timeInSecForIosWeb: 1,
                      backgroundColor: Colors.red,
                      textColor: Colors.white,
                      fontSize: 16.0,
                    );
                    return;
                  }
                  if (_secondsRemaining > 0) {
                    final isValid = await _verifyCode(inputCode);
                    if (isValid) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => NewPasswordPage(email: widget.email),
                        ),
                      );
                    } else {
                      Fluttertoast.showToast(
                        msg: "Code invalide ou expiré.",
                        toastLength: Toast.LENGTH_SHORT,
                        gravity: ToastGravity.CENTER,
                        timeInSecForIosWeb: 1,
                        backgroundColor: Colors.red,
                        textColor: Colors.white,
                        fontSize: 16.0,
                      );
                    }
                  } else {
                    Fluttertoast.showToast(
                      msg: "Le temps est écoulé.",
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.CENTER,
                      timeInSecForIosWeb: 1,
                      backgroundColor: Colors.red,
                      textColor: Colors.white,
                      fontSize: 16.0,
                    );
                  }
                }
                /* Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => NewPasswordPage()),
                ); */
              },
              customBackgroundColor: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}
