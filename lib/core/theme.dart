import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryColor = Colors.blue;
  static const Color backgroundColor = Colors.white;

  static const Color textBlack = Colors.black;
  static const Color textRed = Colors.red;
  static const Color textWhite = Colors.white;
  static const Color textGrey = Colors.grey;
  static const Color textBlue = Colors.blueAccent;
  static const Color textOrange = Colors.deepOrangeAccent;
  static const Color textDarkGrey = Colors.grey;
  static const Color textLightGrey = Colors.blueGrey;

  static const Color textGreen= Colors.green;
}

class AppTextStyles {

  //titres  

  static const TextStyle titleFirst = TextStyle(
    fontSize: 50,
    color: AppColors.textBlack,
  );
  static const TextStyle app_name = TextStyle(
    fontSize: 50,
    color: AppColors.textRed,
    fontFamily: 'Pacifico'
  );

  static const TextStyle titleLarge = TextStyle(
    fontSize: 24,
    color: AppColors.textBlack,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 20,
    color: AppColors.textBlack,
  );

  static const TextStyle titleSmall = TextStyle(
    fontSize: 18,
    color: AppColors.textBlack,
  );

  /// body

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    color: AppColors.textGrey,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    color: AppColors.textGrey,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    color: AppColors.textLightGrey,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 14,
    color: AppColors.textWhite,
  );
  static const TextStyle errorText = TextStyle(
    fontSize: 12,
    color: AppColors.textRed,
  );
}

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    primaryColor: AppColors.primaryColor,
    scaffoldBackgroundColor: AppColors.backgroundColor,
    textTheme: const TextTheme(
      titleLarge: AppTextStyles.titleLarge,
      titleMedium: AppTextStyles.titleMedium,
      titleSmall: AppTextStyles.titleSmall,
      bodyLarge: AppTextStyles.bodyLarge,
      bodyMedium: AppTextStyles.bodyMedium,
      bodySmall: AppTextStyles.bodySmall,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.textWhite,
        textStyle: AppTextStyles.buttonText,
      ),
    ),
  );
}
