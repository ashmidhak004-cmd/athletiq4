import 'package:material_ui/material_ui.dart';

import '../../models/athlete_onboarding_data.dart';
import '../../models/athlete_profile_models.dart';
import '../../services/auth_service.dart';
import '../../services/dashboard_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';
import '../anthropometric/anthropometric_intro_screen.dart';
import '../dashboard_screen.dart';
import '../fitness/fitness_intro_screen.dart';
import '../performance/performance_profile_screen.dart';

class AthleteOnboardingScreen extends StatefulWidget {
  const AthleteOnboardingScreen({
    super.key,
    required this.athleteData,
    this.authService,
    this.firestoreService,
  });

  final AthleteOnboardingData athleteData;
  final AuthService? authService;
  final FirestoreService? firestoreService;

  @override
  State<AthleteOnboardingScreen> createState() =>
      _AthleteOnboardingScreenState();
}

class _AthleteOnboardingScreenState extends State<AthleteOnboardingScreen> {
  final DashboardService _dashboardService = DashboardService();
  ProfileCompletionSummary _completion = const ProfileCompletionSummary();
  bool _isLoading = true;
  String? _completionError;

  @override
  void initState() {
    super.initState();
    _loadCompletion();
  }

  Future<void> _loadCompletion() async {
    setState(() => _isLoading = true);
    try {
      final summary = await _dashboardService.getProfileCompletion(
        widget.athleteData.uid,
      );
      if (mounted) {
        setState(() {
          _completion = summary;
          _completionError = null;
          _isLoading = false;
        });
      }
    } catch (error, stackTrace) {
      debugPrint('Unable to load onboarding completion: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) {
        setState(() {
          _completionError = 'Unable to load onboarding progress: $error';
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_completionError!),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }

  void _skipToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => DashboardScreen(
          athleteData: widget.athleteData,
          authService: widget.authService,
          firestoreService: widget.firestoreService,
        ),
      ),
      (_) => false,
    );
  }

  String _buttonLabel(String status) {
    switch (status) {
      case 'Completed':
        return 'Edit';
      case 'In Progress':
        return 'Continue';
      default:
        return 'Start';
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.athleteData.fullName.trim().isNotEmpty
        ? widget.athleteData.fullName.trim()
        : 'Athlete';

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
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadCompletion,
            color: AppColors.electricBlueBright,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.electricBlueBright,
                                      AppColors.electricBlue,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.bolt_rounded,
                                  color: AppColors.white,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'AthletiQ',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: _skipToHome,
                            child: const Text(
                              'Skip to Home',
                              style: TextStyle(
                                color: AppColors.electricBlueBright,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Hi, $name',
                        style: const TextStyle(
                          color: AppColors.electricBlueBright,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Welcome to AthletiQ!',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Let's understand your athletic potential and build your personalized athlete profile.",
                        style: TextStyle(
                          color: AppColors.mutedWhite,
                          fontSize: 14.5,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.cardNavy,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.inputBorder.withValues(
                              alpha: 0.75,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Onboarding Progress',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  _isLoading
                                      ? '...'
                                      : '${_completion.overallPercentage}%',
                                  style: const TextStyle(
                                    color: AppColors.electricBlueBright,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: _completion.overallPercentage / 100.0,
                                minHeight: 8,
                                backgroundColor: AppColors.inputFill,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.electricBlueBright,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _PillarCard(
                        number: 'PROFILE 01',
                        title: 'ANTHROPOMETRIC PROFILE',
                        description: 'Height, weight, arm span, sitting height, leg length, stride length, and optional body fat.',
                        icon: Icons.accessibility_new_rounded,
                        percentage: _completion.anthropometricPercentage,
                        status: _completion.anthropometricStatus,
                        buttonLabel: _buttonLabel(
                          _completion.anthropometricStatus,
                        ),
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => AnthropometricIntroScreen(
                                uid: widget.athleteData.uid,
                              ),
                            ),
                          );
                          _loadCompletion();
                        },
                      ),
                      const SizedBox(height: 14),
                      _PillarCard(
                        number: 'PROFILE 02',
                        title: 'FITNESS ASSESSMENT PROFILE',
                        description: 'Strength, speed, endurance, flexibility, and coordination & agility evaluations.',
                        icon: Icons.fitness_center_rounded,
                        percentage: _completion.fitnessPercentage,
                        status: _completion.fitnessStatus,
                        buttonLabel: _buttonLabel(_completion.fitnessStatus),
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => FitnessIntroScreen(
                                uid: widget.athleteData.uid,
                              ),
                            ),
                          );
                          _loadCompletion();
                        },
                      ),
                      const SizedBox(height: 14),
                      _PillarCard(
                        number: 'PROFILE 03',
                        title: 'EVENT & PERFORMANCE PROFILE',
                        description: 'Record your athletics events, personal bests and performance history.',
                        icon: Icons.emoji_events_outlined,
                        percentage: _completion.performancePercentage,
                        status: _completion.performanceStatus,
                        buttonLabel: _buttonLabel(
                          _completion.performanceStatus,
                        ),
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PerformanceProfileScreen(
                                uid: widget.athleteData.uid,
                              ),
                            ),
                          );
                          _loadCompletion();
                        },
                      ),
                      if (_completionError != null) ...[
                        const SizedBox(height: 20),
                        Text(
                          _completionError!,
                          style: const TextStyle(
                            color: AppColors.errorRed,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PillarCard extends StatelessWidget {
  const _PillarCard({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
    required this.percentage,
    required this.status,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String number;
  final String title;
  final String description;
  final IconData icon;
  final int percentage;
  final String status;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardNavy,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.inputBorder.withValues(alpha: 0.75),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: Icon(icon, color: AppColors.electricBlueBright),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      number,
                      style: const TextStyle(
                        color: AppColors.electricBlueBright,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: Text(
                  '$percentage% • $status',
                  style: const TextStyle(
                    color: AppColors.mutedWhite,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: const TextStyle(
              color: AppColors.mutedWhite,
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricBlue,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                buttonLabel,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
