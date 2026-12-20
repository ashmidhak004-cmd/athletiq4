import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/athlete_onboarding_data.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';

/// Root authentication gate that keeps persisted Firebase Auth sessions signed in.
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
  late final Stream<User?> _authStateStream = _auth.authStateChanges;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStateStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _AuthLoadingScreen();
        }

        final user = snapshot.data;
        if (user == null) {
          return LoginScreen(authService: _auth, firestoreService: _firestore);
        }

        return _AuthenticatedDestination(
          key: ValueKey<String>(user.uid),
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
    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.darkNavy, AppColors.navySurface],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.electricBlueBright,
                      AppColors.electricBlue,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.white,
                  size: 38,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'AthletiQ',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(
                color: AppColors.electricBlueBright,
              ),
              const SizedBox(height: 14),
              const Text(
                'Checking session...',
                style: TextStyle(
                  color: AppColors.mutedWhite,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthenticatedDestination extends StatefulWidget {
  const _AuthenticatedDestination({
    super.key,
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

  @override
  void didUpdateWidget(covariant _AuthenticatedDestination oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid) {
      _destinationFuture = _loadDestination();
    }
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

  Future<void> _signOut() async {
    try {
      await widget.authService.signOut();
    } catch (_) {
      // Auth state listener will keep user on this screen if sign-out fails.
    }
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
                      style: TextStyle(color: AppColors.white, fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _destinationFuture = _loadDestination();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.electricBlue,
                        foregroundColor: AppColors.white,
                      ),
                      child: const Text('Try Again'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _signOut,
                      child: const Text(
                        'Sign Out',
                        style: TextStyle(color: AppColors.electricBlueBright),
                      ),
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
