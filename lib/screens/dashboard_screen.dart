import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/athlete_onboarding_data.dart';
import '../models/athlete_profile_models.dart';
import '../services/auth_service.dart';
import '../services/dashboard_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import 'login_screen.dart';
import 'onboarding/athlete_onboarding_screen.dart';
import 'performance/performance_profile_screen.dart';
import 'fitness/fitness_intro_screen.dart';
import 'modules/athlete_profile_module_screen.dart';
import 'modules/injury_recovery_module_screen.dart';
import 'modules/movement_analysis_module_screen.dart';
import 'modules/training_plan_module_screen.dart';

/// Main athlete dashboard with 5-tab navigation and live Firestore/FastAPI data.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.athleteData,
    this.authService,
    this.firestoreService,
    this.dashboardService,
  });

  final AthleteOnboardingData athleteData;
  final AuthService? authService;
  final FirestoreService? firestoreService;
  final DashboardService? dashboardService;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardService _dashboardService =
      widget.dashboardService ??
      DashboardService(authService: widget.authService);

  int _currentIndex = 0;
  ProfileCompletionSummary _completion = const ProfileCompletionSummary();

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final uid = widget.athleteData.uid;

    try {
      final summary = await _dashboardService.getProfileCompletion(uid);
      if (mounted) {
        setState(() {
          _completion = summary;
        });
      }
    } catch (error, stackTrace) {
      debugPrint('Unable to load dashboard completion: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _handleLogout() async {
    final auth = widget.authService ?? AuthService();
    try {
      await auth.signOut();
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message?.trim().isNotEmpty == true
                ? 'Unable to log out: ${error.message}'
                : 'Unable to log out. Please try again.',
          ),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to log out. Please try again.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
          authService: widget.authService,
          firestoreService: widget.firestoreService,
        ),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020D26),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _currentIndex,
          children: [
            _buildHomeTab(),
            AthleteProfileModuleScreen(athleteData: widget.athleteData),
            _buildTrainingTab(),
            _buildAnalysisTab(),
            _buildMoreTab(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildBottomNavigation() {
    const selectedColor = Color(0xFF12C5F5);
    const unselectedColor = Color(0xFFA7B9D8);

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF07162F),
        border: Border(top: BorderSide(color: Color(0xFF243E68), width: 0.8)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 70,
          child: Row(
            children: [
              _navItem(
                Icons.home_rounded,
                'Home',
                0,
                selectedColor,
                unselectedColor,
              ),
              _navItem(
                Icons.person_outline_rounded,
                'Profile',
                1,
                selectedColor,
                unselectedColor,
              ),
              _navItem(
                Icons.fitness_center_rounded,
                'Training',
                2,
                selectedColor,
                unselectedColor,
              ),
              _navItem(
                Icons.bar_chart_rounded,
                'Analysis',
                3,
                selectedColor,
                unselectedColor,
              ),
              _navItem(
                Icons.more_horiz_rounded,
                'More',
                4,
                selectedColor,
                unselectedColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    int index,
    Color selected,
    Color unselected,
  ) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _currentIndex = index);
          if (index == 0) {
            _loadDashboardData();
          }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 26, color: isSelected ? selected : unselected),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? selected : unselected,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab() {
    final displayName = widget.athleteData.fullName.trim().isNotEmpty
        ? widget.athleteData.fullName.trim()
        : 'Athlete';

    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      color: const Color(0xFF12C5F5),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            const SizedBox(height: 26),
            _buildWelcomeRow(displayName),
            const SizedBox(height: 22),
            _buildProfileCompletionCard(),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 18.0;
                final width = (constraints.maxWidth - spacing) / 2;
                return Wrap(
                  spacing: spacing,
                  runSpacing: 18,
                  children: [
                    _featureCard(
                      width,
                      'Athlete Profile',
                      Icons.person_outline_rounded,
                      const Color(0xFF12C5F5),
                      () => setState(() => _currentIndex = 1),
                    ),
                    _featureCard(
                      width,
                      'Fitness Assessment',
                      Icons.bar_chart_rounded,
                      const Color(0xFF12C5F5),
                      () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                FitnessIntroScreen(uid: widget.athleteData.uid),
                          ),
                        );
                        _loadDashboardData();
                      },
                    ),
                    _featureCard(
                      width,
                      'Event & Performance Profile',
                      Icons.emoji_events_outlined,
                      const Color(0xFF12C5F5),
                      () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PerformanceProfileScreen(
                              uid: widget.athleteData.uid,
                            ),
                          ),
                        );
                        _loadDashboardData();
                      },
                    ),
                    _featureCard(
                      width,
                      'Training Plan',
                      Icons.calendar_month_rounded,
                      const Color(0xFF12C5F5),
                      () => setState(() => _currentIndex = 2),
                    ),
                    _featureCard(
                      width,
                      'Movement Analysis',
                      Icons.camera_alt_outlined,
                      const Color(0xFF12C5F5),
                      () => setState(() => _currentIndex = 3),
                    ),
                    _featureCard(
                      width,
                      'Performance Monitoring',
                      Icons.show_chart_rounded,
                      const Color(0xFF12C5F5),
                      () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PerformanceProfileScreen(
                              uid: widget.athleteData.uid,
                            ),
                          ),
                        );
                        _loadDashboardData();
                      },
                    ),
                    _featureCard(
                      width,
                      'Injury & Recovery',
                      Icons.health_and_safety_outlined,
                      const Color(0xFFFF4F78),
                      () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const InjuryRecoveryModuleScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            color: const Color(0xFF078CF5),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 38),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Text(
            'AthletiQ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 31,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No new notifications.')),
          ),
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: Colors.white,
            size: 30,
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeRow(String displayName) {
    final firstName = displayName.trim().split(RegExp(r'\s+')).first;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, $firstName 👋',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 31,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Ready for your next session?',
                style: TextStyle(color: Color(0xFFA7B9D8), fontSize: 19),
              ),
            ],
          ),
        ),
        Container(
          width: 112,
          height: 112,
          margin: const EdgeInsets.only(left: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF172F58), Color(0xFF0A1B38)],
            ),
          ),
          child: const Icon(
            Icons.directions_run_rounded,
            color: Color(0xFFCBD9F2),
            size: 72,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCompletionCard() {
    final completedSections = [
      _completion.anthropometricStatus,
      _completion.fitnessStatus,
      _completion.performanceStatus,
    ].where((status) => status == 'Completed').length;

    return InkWell(
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AthleteOnboardingScreen(
              athleteData: widget.athleteData,
              authService: widget.authService,
              firestoreService: widget.firestoreService,
            ),
          ),
        );
        _loadDashboardData();
      },
      borderRadius: BorderRadius.circular(28),
      child: Container(
        height: 176,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF172F58), Color(0xFF0A1B38)],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFF078CF5), width: 1.2),
        ),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 116,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: (_completion.overallPercentage / 100).clamp(
                      0.0,
                      1.0,
                    ),
                    strokeWidth: 10,
                    backgroundColor: const Color(0xFF244173),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF12C5F5),
                    ),
                  ),
                  Text(
                    '${_completion.overallPercentage}%',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 1,
              height: 96,
              color: const Color(0xFF7EA0CB).withValues(alpha: 0.6),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Profile Completion',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$completedSections of 3 sections completed',
                    style: const TextStyle(
                      color: Color(0xFFA7B9D8),
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFCBD9F2),
              size: 34,
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureCard(
    double width,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return SizedBox(
      width: width,
      height: 112,
      child: Material(
        color: const Color(0xFF0B2045),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF1E3F70)),
            ),
            child: Row(
              children: [
                SizedBox(width: 48, child: Icon(icon, color: color, size: 43)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrainingTab() {
    return const TrainingPlanModuleScreen();
  }

  Widget _buildAnalysisTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Analysis',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        _analysisTile(
          Icons.directions_run_rounded,
          'Movement Analysis',
          'Upload or record exercise videos',
          () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const MovementAnalysisModuleScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _analysisTile(
          Icons.emoji_events_rounded,
          'Performance Monitoring',
          'Personal bests and event progress',
          () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    PerformanceProfileScreen(uid: widget.athleteData.uid),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _analysisTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Material(
      color: AppColors.cardNavy,
      borderRadius: BorderRadius.circular(18),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.inputFill,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.electricBlueBright),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AppColors.mutedWhite),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.mutedWhite,
        ),
      ),
    );
  }

  Widget _buildMoreTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'More',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        _analysisTile(
          Icons.person_rounded,
          'Athlete Profile',
          'Personal and anthropometric information',
          () => setState(() => _currentIndex = 1),
        ),
        const SizedBox(height: 12),
        _analysisTile(
          Icons.health_and_safety_rounded,
          'Injury & Recovery',
          'Recovery status and injury history',
          () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const InjuryRecoveryModuleScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _analysisTile(
          Icons.settings_rounded,
          'Settings',
          'Account and application settings',
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Settings will be available in a future update.'),
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: _handleLogout,
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Logout'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.errorRed,
            foregroundColor: AppColors.white,
            minimumSize: const Size.fromHeight(50),
          ),
        ),
      ],
    );
  }
}
