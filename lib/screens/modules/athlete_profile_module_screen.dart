import 'package:material_ui/material_ui.dart';

import '../../models/athlete_onboarding_data.dart';
import '../../models/athlete_profile_models.dart';
import '../../services/anthropometric_service.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../anthropometric/anthropometric_intro_screen.dart';
import 'edit_athlete_profile_screen.dart';

class AthleteProfileModuleScreen extends StatefulWidget {
  const AthleteProfileModuleScreen({super.key, required this.athleteData});

  final AthleteOnboardingData athleteData;

  @override
  State<AthleteProfileModuleScreen> createState() =>
      _AthleteProfileModuleScreenState();
}

class _AthleteProfileModuleScreenState
    extends State<AthleteProfileModuleScreen> {
  final AnthropometricService _service = AnthropometricService();
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  AnthropometricProfile? _profile;
  AthleteOnboardingData? _personalData;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _service.getLatestProfile(widget.athleteData.uid),
        _firestoreService.getAthleteProfileData(widget.athleteData.uid),
      ]);
      if (!mounted) return;

      final profile = results[0] as AnthropometricProfile?;
      final personalMap = results[1] as Map<String, dynamic>?;
      final personalData = AthleteOnboardingData.fromFirestore(
        personalMap,
        fallbackUid: widget.athleteData.uid,
        fallbackName: widget.athleteData.fullName,
        fallbackEmail:
            _authService.currentUserEmail ?? widget.athleteData.email,
      );

      setState(() {
        _profile = profile;
        _personalData = personalData;
      });
    } catch (error) {
      if (mounted) setState(() => _error = 'Unable to load profile: $error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _personalData ?? widget.athleteData;
    final name = data.fullName.trim().isNotEmpty
        ? data.fullName.trim()
        : 'Athlete';

    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        title: const Text('Athlete Profile'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: AppColors.errorRed),
                      ),
                    ),
                  _section('Personal Information', [
                    _row('Name', name),
                    _row(
                      'Email',
                      data.email.isNotEmpty
                          ? data.email
                          : (_authService.currentUserEmail ?? 'Not available'),
                    ),
                    _row(
                      'Age',
                      data.age != null ? '${data.age} Years' : 'Not specified',
                    ),
                    _row(
                      'Gender',
                      data.gender?.trim().isNotEmpty == true
                          ? data.gender!
                          : 'Not specified',
                    ),
                    _row(
                      'Phone Number',
                      data.phoneNumber.trim().isNotEmpty
                          ? data.phoneNumber.trim()
                          : 'Not specified',
                    ),
                  ]),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final updated = await Navigator.of(context).push<bool>(
                        MaterialPageRoute<bool>(
                          builder: (_) => EditAthleteProfileScreen(
                            initialData: data,
                            authService: _authService,
                            firestoreService: _firestoreService,
                          ),
                        ),
                      );
                      if (updated == true) await _load();
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Profile'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.electricBlueBright,
                      side: const BorderSide(color: AppColors.electricBlue),
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _section('Anthropometric Measurements', [
                    _row(
                      'Height',
                      _profile == null
                          ? 'Not saved'
                          : '${_profile!.heightCm.toStringAsFixed(1)} cm',
                    ),
                    _row(
                      'Weight',
                      _profile == null
                          ? 'Not saved'
                          : '${_profile!.weightKg.toStringAsFixed(1)} kg',
                    ),
                    _row(
                      'BMI',
                      _profile == null
                          ? 'Not saved'
                          : _profile!.bmi.toStringAsFixed(2),
                    ),
                    _row(
                      'Sitting Height',
                      _profile == null
                          ? 'Not saved'
                          : '${_profile!.sittingHeightCm.toStringAsFixed(1)} cm',
                    ),
                    _row(
                      'Arm Span',
                      _profile == null
                          ? 'Not saved'
                          : '${_profile!.armSpanCm.toStringAsFixed(1)} cm',
                    ),
                  ]),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AnthropometricIntroScreen(
                            uid: widget.athleteData.uid,
                            existingProfile: _profile,
                          ),
                        ),
                      );
                      _load();
                    },
                    icon: const Icon(Icons.straighten_rounded),
                    label: Text(
                      _profile == null
                          ? 'Add Anthropometric Profile'
                          : 'Edit Anthropometric Profile',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.electricBlue,
                      foregroundColor: AppColors.white,
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _section(String title, List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardNavy,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ...rows,
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.mutedWhite)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
