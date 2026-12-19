import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'screens/auth_gate.dart';
import 'services/auth_service.dart';
import 'theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final authService = AuthService();
  await authService.ensurePersistentSession();

  runApp(const AthletiQApp());
}

/// Root widget for the AthletiQ Android application.
class AthletiQApp extends StatelessWidget {
  const AthletiQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AthletiQ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkNavy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.electricBlue,
          brightness: Brightness.dark,
          primary: AppColors.electricBlue,
          surface: AppColors.navySurface,
        ),
      ),
      home: const AuthGate(),
    );
  }
}
