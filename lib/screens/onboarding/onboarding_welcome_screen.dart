import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/athlete_onboarding_data.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';
import '../login_screen.dart';
import 'onboarding_flow_screen.dart';

/// Welcome screen displayed to first-time athletes before onboarding begins.
class OnboardingWelcomeScreen extends StatelessWidget {
  const OnboardingWelcomeScreen({
    super.key,
    required this.initialData,
    this.authService,
    this.firestoreService,
  });

  final AthleteOnboardingData initialData;
  final AuthService? authService;
  final FirestoreService? firestoreService;

  Future<void> _signOutToLogin(BuildContext context) async {
    final auth = authService ?? AuthService();
    try {
      await auth.signOut();
    } on FirebaseAuthException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message?.trim().isNotEmpty == true
              ? 'Unable to log out: ${error.message}'
              : 'Unable to log out. Please try again.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to log out. Please try again.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
          authService: authService,
          firestoreService: firestoreService,
        ),
      ),
      (_) => false,
    );
  }

  void _startOnboarding(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OnboardingFlowScreen(
          initialData: initialData,
          authService: authService,
          firestoreService: firestoreService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.darkNavy,
              AppColors.navySurface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'AthletiQ',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Logout',
                      onPressed: () => _signOutToLogin(context),
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: AppColors.mutedWhite,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight - 48).clamp(
                            0.0,
                            double.infinity,
                          ),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: Container(
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                color: AppColors.cardNavy,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: AppColors.inputBorder
                                      .withValues(alpha: 0.75),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.28),
                                    blurRadius: 24,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 78,
                                    height: 78,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppColors.electricBlueBright,
                                          AppColors.electricBlue,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(22),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.electricBlue
                                              .withValues(alpha: 0.35),
                                          blurRadius: 22,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.directions_run_rounded,
                                      color: AppColors.white,
                                      size: 42,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  const Text(
                                    'Hey, Athlete!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    "Let's start by creating your athletic profile.",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.electricBlueBright,
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w600,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'Tell us a little about yourself so AthletiQ can understand your athletic background and help improve your performance.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.mutedWhite,
                                      fontSize: 14.5,
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 32),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 56,
                                    child: ElevatedButton(
                                      onPressed: () =>
                                          _startOnboarding(context),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.electricBlue,
                                        foregroundColor: AppColors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                      ),
                                      child: const Text(
                                        'START',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.1,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
