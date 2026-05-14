import 'package:flutter/material.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/text_widget.dart';

class FirstPage extends StatefulWidget {
  const FirstPage({super.key});

  @override
  State<FirstPage> createState() => _FirstPageState();
}

class _FirstPageState extends State<FirstPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Image.asset(
                'assets/images/accueil_img.jfif',
                width: 280,
                height: 280,
              ),
              MyText(
                text: 'Bienvenue à',
                style: AppTextStyles.titleFirst,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              MyText(
                text: 'ScolaTruck',
                style: AppTextStyles.app_name,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              MyText(
                text:
                    'une plateforme intituive pour suivre l\'éducation de vos enfants.',
                style: AppTextStyles.titleMedium,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 40),
              MyButton(
                widthValue: 390,
                heightValue: 45,
                text: "Commencer",
                onPressed: () {
                  Navigator.push(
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
}
