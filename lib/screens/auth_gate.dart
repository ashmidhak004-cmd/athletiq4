import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/athlete_onboarding_data.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, this.authService, this.firestoreService});

  final AuthService? authService;
  final FirestoreService? firestoreService;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthService _auth = widget.authService ?? AuthService();
  late final FirestoreService _firestore =
      widget.firestoreService ?? FirestoreService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _auth.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _AuthLoadingScreen();
        }

        final user = snapshot.data;
        if (user == null) {
          return LoginScreen(authService: _auth, firestoreService: _firestore);
        }

        return _AuthenticatedDestination(
          uid: user.uid,
          authService: _auth,
          firestoreService: _firestore,
        );
      },
    );
  }
}

class _AuthLoadingScreen extends StatelessWidget {
  const _AuthLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.darkNavy,
      body: Center(
        child: CircularProgressIndicator(color: AppColors.electricBlue),
      ),
    );
  }
}

class _AuthenticatedDestination extends StatefulWidget {
  const _AuthenticatedDestination({
    required this.uid,
    required this.authService,
    required this.firestoreService,
  });

  final String uid;
  final AuthService authService;
  final FirestoreService firestoreService;

  @override
  State<_AuthenticatedDestination> createState() =>
      _AuthenticatedDestinationState();
}

class _AuthenticatedDestinationState extends State<_AuthenticatedDestination> {
  late Future<AthleteOnboardingData> _destinationFuture;

  @override
  void initState() {
    super.initState();
    _destinationFuture = _loadDestination();
  }

  Future<AthleteOnboardingData> _loadDestination() async {
    final profileData = await widget.firestoreService.getAthleteProfileData(
      widget.uid,
    );
    return AthleteOnboardingData.fromFirestore(
      profileData,
      fallbackUid: widget.uid,
      fallbackName: widget.authService.currentUserDisplayName,
      fallbackEmail: widget.authService.currentUserEmail,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AthleteOnboardingData>(
      future: _destinationFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _AuthLoadingScreen();
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: AppColors.darkNavy,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Unable to load your athlete profile.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.white),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _destinationFuture = _loadDestination();
                        });
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final data = snapshot.data!;
        return DashboardScreen(
          athleteData: data,
          authService: widget.authService,
          firestoreService: widget.firestoreService,
        );
      },
    );
  }
}
