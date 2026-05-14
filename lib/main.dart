import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:gestion_archive/domain/usecases/user/complete_profile_usecase.dart';
import 'package:gestion_archive/presentation/cubit/abonnement/subscription_cubit.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/credential/credential_cubit.dart';
import 'package:gestion_archive/presentation/cubit/document_scolaire/document_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etiquette/etiquette_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
import 'package:gestion_archive/presentation/cubit/offre/offre_cubit.dart';
import 'package:gestion_archive/presentation/cubit/role/role_cubit.dart';
import 'package:gestion_archive/presentation/cubit/type_abonnement/type_abonnement_cubit.dart';
import 'package:gestion_archive/presentation/cubit/user/user_cubit.dart';
import 'package:gestion_archive/presentation/pages/comptes_enfants/avant_dashboard/comptes_page.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/presentation/widgets/inactivity_detector.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _setupWebViewPlatform();
  
  await dotenv.load(fileName: "assets/.env");
  if (!kIsWeb) {
    Stripe.publishableKey = dotenv.env['STRIPE_PUBLISHABLE_KEY'] ?? '';
    await Stripe.instance.applySettings();
  }
  await initializeDateFormatting('fr_FR', null);
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyADecVVTI301nLaj9LzqmpoeUC2D22zumI",
        authDomain: "schoollife-track.firebaseapp.com",
        projectId: "schoollife-track",
        storageBucket: "schoollife-track.firebasestorage.app",
        messagingSenderId: "668131323795",
        appId: "1:668131323795:web:03decbd90eb6c1f8f78266",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  await di.init();
  runApp(MyApp());
}

void _setupWebViewPlatform() {
  // Initialisation pour Android
  WebViewPlatform.instance ??= AndroidWebViewPlatform();
  // Initialisation pour iOS
  WebViewPlatform.instance ??= WebKitWebViewPlatform();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  static final RouteObserver<ModalRoute> routeObserver =
      RouteObserver<ModalRoute>();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        Provider<CompleteProfileUsecase>(
          create: (_) => di.sl<CompleteProfileUsecase>(),
        ),
        BlocProvider<AuthCubit>(
          create: (_) => di.sl<AuthCubit>()..appStarted(),
        ),
        BlocProvider<CredentialCubit>(create: (_) => di.sl<CredentialCubit>()),
        BlocProvider<RoleCubit>(
          create: (_) => di.sl<RoleCubit>()..fetchRoles(),
        ),
        BlocProvider<OffreCubit>(
          create: (_) => di.sl<OffreCubit>()..fetchOffres(),
        ),
        BlocProvider<TypeAbonnementCubit>(
          create: (_) => di.sl<TypeAbonnementCubit>()..fetchTypeAbonnements(),
        ),
        BlocProvider<EtudiantCubit>(create: (_) => di.sl<EtudiantCubit>()),
        BlocProvider<SubscriptionCubit>(
          create: (_) => di.sl<SubscriptionCubit>(),
        ),
        BlocProvider<UserCubit>(create: (_) => di.sl<UserCubit>()),
        BlocProvider<EtiquetteCubit>(create: (_) => di.sl<EtiquetteCubit>()),
        BlocProvider<DocumentCubit>(create: (_) => di.sl<DocumentCubit>()),
      ],
      child: InactivityDetector(
        inactivityDuration: const Duration(minutes: 60),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          initialRoute: '/',
          routes: {
            '/': (context) {
              return BlocBuilder<AuthCubit, AuthState>(
                builder: (context, authState) {
                  if (authState is AuthenticatedState) {
                    return ComptesPage(uid: authState.uid);
                  } else {
                    return LoginPage();
                  }
                },
              );
            },
          },
          navigatorObservers: [routeObserver],
        ),
      ),
    );
  }
}