import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/athlete_profile_models.dart';
import '../../services/anthropometric_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';
import 'anthropometric_summary_screen.dart';

class AnthropometricStepsScreen extends StatefulWidget {
  const AnthropometricStepsScreen({
    super.key,
    required this.uid,
    this.existingProfile,
  });

  final String uid;
  final AnthropometricProfile? existingProfile;

  @override
  State<AnthropometricStepsScreen> createState() =>
      _AnthropometricStepsScreenState();
}

class _AnthropometricStepsScreenState extends State<AnthropometricStepsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = AnthropometricService();
  final _firestoreService = FirestoreService();

  static const List<String> _genders = [
    'Male',
    'Female',
    'Other',
    'Prefer not to say',
  ];

  // Section 01 - Athlete Information (3 fields)
  late final TextEditingController _nameCtrl;
  late final TextEditingController _ageCtrl;
  String _selectedGender = 'Prefer not to say';

  // Section 02 - Basic Body Measurements (3 fields)
  late final TextEditingController _heightCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _sittingHeightCtrl;

  // Section 03 - Limb Measurements (3 fields)
  late final TextEditingController _armSpanCtrl;
  late final TextEditingController _armLengthCtrl;
  late final TextEditingController _legLengthCtrl;

  // Section 04 - Body Circumference (7 fields)
  late final TextEditingController _chestCtrl;
  late final TextEditingController _waistCtrl;
  late final TextEditingController _hipCtrl;
  late final TextEditingController _thighCtrl;
  late final TextEditingController _calfCtrl;
  late final TextEditingController _bicepsCtrl;
  late final TextEditingController _forearmCtrl;

  bool _isSaving = false;
  bool _isLoadingProfile = true;
  String? _profileLoadError;

  @override
  void initState() {
    super.initState();
    final p = widget.existingProfile;
    _nameCtrl = TextEditingController(text: p?.athleteName ?? '');
    _ageCtrl = TextEditingController(
      text: p != null && p.age > 0 ? '${p.age}' : '',
    );
    if (p != null && _genders.contains(p.gender)) {
      _selectedGender = p.gender;
    }

    _heightCtrl = TextEditingController(
      text: p != null && p.heightCm > 0 ? _formatValue(p.heightCm) : '',
    );
    _weightCtrl = TextEditingController(
      text: p != null && p.weightKg > 0 ? _formatValue(p.weightKg) : '',
    );
    _sittingHeightCtrl = TextEditingController(
      text: p != null && p.sittingHeightCm > 0
          ? _formatValue(p.sittingHeightCm)
          : '',
    );

    _armSpanCtrl = TextEditingController(
      text: p != null && p.armSpanCm > 0 ? _formatValue(p.armSpanCm) : '',
    );
    _armLengthCtrl = TextEditingController(
      text: p != null && p.armLengthCm > 0 ? _formatValue(p.armLengthCm) : '',
    );
    _legLengthCtrl = TextEditingController(
      text: p != null && p.legLengthCm > 0 ? _formatValue(p.legLengthCm) : '',
    );

    _chestCtrl = TextEditingController(
      text: p?.chestCircumferenceCm != null ? '${p!.chestCircumferenceCm}' : '',
    );
    _waistCtrl = TextEditingController(
      text: p?.waistCircumferenceCm != null ? '${p!.waistCircumferenceCm}' : '',
    );
    _hipCtrl = TextEditingController(
      text: p?.hipCircumferenceCm != null ? '${p!.hipCircumferenceCm}' : '',
    );
    _thighCtrl = TextEditingController(
      text: p?.thighCircumferenceCm != null ? '${p!.thighCircumferenceCm}' : '',
    );
    _calfCtrl = TextEditingController(
      text: p?.calfCircumferenceCm != null ? '${p!.calfCircumferenceCm}' : '',
    );
    _bicepsCtrl = TextEditingController(
      text: p?.bicepsCircumferenceCm != null
          ? '${p!.bicepsCircumferenceCm}'
          : '',
    );
    _forearmCtrl = TextEditingController(
      text: p?.forearmCircumferenceCm != null
          ? '${p!.forearmCircumferenceCm}'
          : '',
    );

    _loadExistingProfile();
  }

  String _formatValue(double? value) {
    if (value == null) return '';
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
  }

  void _applyProfile(AnthropometricProfile p) {
    _nameCtrl.text = p.athleteName;
    _ageCtrl.text = p.age > 0 ? '${p.age}' : '';
    if (_genders.contains(p.gender)) {
      _selectedGender = p.gender;
    }

    _heightCtrl.text = p.heightCm > 0 ? _formatValue(p.heightCm) : '';
    _weightCtrl.text = p.weightKg > 0 ? _formatValue(p.weightKg) : '';
    _sittingHeightCtrl.text = p.sittingHeightCm > 0
        ? _formatValue(p.sittingHeightCm)
        : '';
    _armSpanCtrl.text = p.armSpanCm > 0 ? _formatValue(p.armSpanCm) : '';
    _armLengthCtrl.text = p.armLengthCm > 0 ? _formatValue(p.armLengthCm) : '';
    _legLengthCtrl.text = p.legLengthCm > 0 ? _formatValue(p.legLengthCm) : '';

    _chestCtrl.text = _formatValue(p.chestCircumferenceCm);
    _waistCtrl.text = _formatValue(p.waistCircumferenceCm);
    _hipCtrl.text = _formatValue(p.hipCircumferenceCm);
    _thighCtrl.text = _formatValue(p.thighCircumferenceCm);
    _calfCtrl.text = _formatValue(p.calfCircumferenceCm);
    _bicepsCtrl.text = _formatValue(p.bicepsCircumferenceCm);
    _forearmCtrl.text = _formatValue(p.forearmCircumferenceCm);
  }

  Future<void> _loadExistingProfile() async {
    try {
      final profile = await _service.getLatestProfile(widget.uid);
      if (!mounted) return;

      if (profile != null) {
        setState(() {
          _applyProfile(profile);
          _profileLoadError = null;
          _isLoadingProfile = false;
        });
        return;
      }

      setState(() {
        _profileLoadError = null;
        _isLoadingProfile = false;
      });
      await _prefillFromRegisteredAthlete();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _profileLoadError = 'Unable to load saved measurements: $error';
        _isLoadingProfile = false;
      });
    }
  }

  Future<void> _prefillFromRegisteredAthlete() async {
    try {
      final data = await _firestoreService.getAthleteProfileData(widget.uid);
      if (data == null || !mounted) return;

      if (_nameCtrl.text.trim().isEmpty) {
        final fullName = (data['fullName'] as String?)?.trim() ?? '';
        if (fullName.isNotEmpty) _nameCtrl.text = fullName;
      }

      if (_ageCtrl.text.trim().isEmpty) {
        DateTime? dob;
        final rawDob = data['dateOfBirth'];
        if (rawDob is Timestamp) {
          dob = rawDob.toDate();
        } else if (rawDob is String) {
          dob = DateTime.tryParse(rawDob);
        }
        if (dob != null) {
          final now = DateTime.now();
          int age = now.year - dob.year;
          if (now.month < dob.month ||
              (now.month == dob.month && now.day < dob.day)) {
            age--;
          }
          if (age > 0) _ageCtrl.text = '$age';
        }
      }

      final regGender = (data['gender'] as String?)?.trim();
      if (regGender != null &&
          _genders.contains(regGender) &&
          widget.existingProfile == null) {
        setState(() => _selectedGender = regGender);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load registered athlete details: $error'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    } finally {
      setState(() {
        _isLoadingProfile = false;
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _sittingHeightCtrl.dispose();
    _armSpanCtrl.dispose();
    _armLengthCtrl.dispose();
    _legLengthCtrl.dispose();
    _chestCtrl.dispose();
    _waistCtrl.dispose();
    _hipCtrl.dispose();
    _thighCtrl.dispose();
    _calfCtrl.dispose();
    _bicepsCtrl.dispose();
    _forearmCtrl.dispose();
    super.dispose();
  }

  double? _parseOptional(TextEditingController ctrl) {
    final raw = ctrl.text.trim();
    if (raw.isEmpty) return null;
    return double.tryParse(raw);
  }

  Future<void> _save({required bool isDraft}) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!isDraft) {
      final circCtrls = [
        _chestCtrl,
        _waistCtrl,
        _hipCtrl,
        _thighCtrl,
        _calfCtrl,
        _bicepsCtrl,
        _forearmCtrl,
      ];
      if (circCtrls.any((c) => c.text.trim().isEmpty)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please complete all Body Circumference fields or tap Save Draft.',
            ),
            backgroundColor: AppColors.errorRed,
          ),
        );
        return;
      }
    }

    setState(() => _isSaving = true);
    try {
      final height = double.parse(_heightCtrl.text.trim());
      final weight = double.parse(_weightCtrl.text.trim());
      final profile = AnthropometricProfile(
        id: widget.existingProfile?.id ?? '',
        uid: widget.uid,
        athleteName: _nameCtrl.text.trim(),
        age: int.parse(_ageCtrl.text.trim()),
        gender: _selectedGender,
        heightCm: height,
        weightKg: weight,
        bmi: AnthropometricProfile.calculateBmi(weight, height),
        sittingHeightCm: double.parse(_sittingHeightCtrl.text.trim()),
        armSpanCm: double.parse(_armSpanCtrl.text.trim()),
        armLengthCm: double.parse(_armLengthCtrl.text.trim()),
        legLengthCm: double.parse(_legLengthCtrl.text.trim()),
        chestCircumferenceCm: _parseOptional(_chestCtrl),
        waistCircumferenceCm: _parseOptional(_waistCtrl),
        hipCircumferenceCm: _parseOptional(_hipCtrl),
        thighCircumferenceCm: _parseOptional(_thighCtrl),
        calfCircumferenceCm: _parseOptional(_calfCtrl),
        bicepsCircumferenceCm: _parseOptional(_bicepsCtrl),
        forearmCircumferenceCm: _parseOptional(_forearmCtrl),
        isDraft: isDraft,
      );

      final saved = await _service.saveProfile(profile);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              AnthropometricSummaryScreen(uid: widget.uid, profile: saved),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save measurements: $e'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  void _showInstruction(String title, String howTo) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.inputBorder.withValues(alpha: 0.8)),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
        content: Text(
          howTo,
          style: const TextStyle(
            color: AppColors.mutedWhite,
            fontSize: 14,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Got it',
              style: TextStyle(
                color: AppColors.electricBlueBright,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: const Text('Anthropometric Profile'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.darkNavy, AppColors.navySurface],
          ),
        ),
        child: _isLoadingProfile
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.electricBlue),
              )
            : SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const spacing = 10.0;
                    final availableWidth = constraints.maxWidth - 32;
                    final cols = availableWidth >= 720 ? 3 : 2;
                    final tileWidth =
                        (availableWidth - spacing * (cols - 1)) / cols;

                    return Form(
                      key: _formKey,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (_profileLoadError != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                _profileLoadError!,
                                style: const TextStyle(
                                  color: AppColors.errorRed,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          _sectionHeader(
                            'SECTION 01',
                            'Athlete Information',
                            Icons.person_outline_rounded,
                          ),
                          Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              SizedBox(
                                width: availableWidth,
                                child: _textTile(
                                  label: 'Athlete Name',
                                  icon: Icons.person_outline_rounded,
                                  controller: _nameCtrl,
                                  hint: 'Enter full name',
                                ),
                              ),
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Age',
                                  unit: 'Years',
                                  icon: Icons.cake_outlined,
                                  controller: _ageCtrl,
                                  isInteger: true,
                                  min: 5,
                                  max: 119,
                                  invalidMsg:
                                      'Age must be a positive whole number.',
                                ),
                              ),
                              SizedBox(width: tileWidth, child: _genderTile()),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _sectionHeader(
                            'SECTION 02',
                            'Basic Body Measurements',
                            Icons.accessibility_new_rounded,
                          ),
                          Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Height',
                                  unit: 'cm',
                                  icon: Icons.height_rounded,
                                  controller: _heightCtrl,
                                  howTo: 'Stand barefoot against a wall, heels together, looking straight ahead.',
                                  min: 50,
                                  max: 299,
                                  invalidMsg: 'Please enter a valid height.',
                                ),
                              ),
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Weight',
                                  unit: 'kg',
                                  icon: Icons.monitor_weight_outlined,
                                  controller: _weightCtrl,
                                  howTo: 'Measure on a calibrated scale in light training attire.',
                                  min: 20,
                                  max: 349,
                                  invalidMsg: 'Please enter a valid weight.',
                                ),
                              ),
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Sitting Height',
                                  unit: 'cm',
                                  icon:
                                      Icons.airline_seat_recline_normal_rounded,
                                  controller: _sittingHeightCtrl,
                                  howTo: 'Sit upright on a flat bench; measure from seat surface to top of head.',
                                  min: 30,
                                  max: 179,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _sectionHeader(
                            'SECTION 03',
                            'Limb Measurements',
                            Icons.straighten_rounded,
                          ),
                          Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Arm Span',
                                  unit: 'cm',
                                  icon: Icons.open_in_full_rounded,
                                  controller: _armSpanCtrl,
                                  howTo: 'Extend both arms horizontally; measure fingertip to fingertip.',
                                  min: 50,
                                  max: 319,
                                ),
                              ),
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Arm Length',
                                  unit: 'cm',
                                  icon: Icons.straighten_rounded,
                                  controller: _armLengthCtrl,
                                  howTo: 'Measure from the acromion (shoulder tip) to the tip of the middle finger.',
                                  min: 20,
                                  max: 179,
                                ),
                              ),
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Leg Length',
                                  unit: 'cm',
                                  icon: Icons.accessibility_new_rounded,
                                  controller: _legLengthCtrl,
                                  howTo: 'Measure from the iliac crest (hip bone) straight down to the floor.',
                                  min: 30,
                                  max: 179,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _sectionHeader(
                            'SECTION 04',
                            'Body Circumference',
                            Icons.radar_rounded,
                          ),
                          Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Chest',
                                  unit: 'cm',
                                  icon: Icons.radar_rounded,
                                  controller: _chestCtrl,
                                  howTo: 'Wrap tape horizontally around the fullest part of the chest.',
                                  min: 30,
                                  max: 249,
                                  required: false,
                                ),
                              ),
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Waist',
                                  unit: 'cm',
                                  icon: Icons.radar_rounded,
                                  controller: _waistCtrl,
                                  howTo: 'Measure around the narrowest part of the waist above the navel.',
                                  min: 30,
                                  max: 249,
                                  required: false,
                                ),
                              ),
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Hip',
                                  unit: 'cm',
                                  icon: Icons.radar_rounded,
                                  controller: _hipCtrl,
                                  howTo: 'Measure horizontally around the widest part of the hips.',
                                  min: 30,
                                  max: 249,
                                  required: false,
                                ),
                              ),
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Thigh',
                                  unit: 'cm',
                                  icon: Icons.radar_rounded,
                                  controller: _thighCtrl,
                                  howTo: 'Measure around the mid-thigh with weight evenly distributed.',
                                  min: 20,
                                  max: 149,
                                  required: false,
                                ),
                              ),
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Calf',
                                  unit: 'cm',
                                  icon: Icons.radar_rounded,
                                  controller: _calfCtrl,
                                  howTo: 'Measure around the widest point of the calf muscle.',
                                  min: 15,
                                  max: 99,
                                  required: false,
                                ),
                              ),
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Biceps',
                                  unit: 'cm',
                                  icon: Icons.radar_rounded,
                                  controller: _bicepsCtrl,
                                  howTo: 'Measure around the mid-upper arm consistently.',
                                  min: 15,
                                  max: 99,
                                  required: false,
                                ),
                              ),
                              SizedBox(
                                width: tileWidth,
                                child: _numTile(
                                  label: 'Forearm',
                                  unit: 'cm',
                                  icon: Icons.radar_rounded,
                                  controller: _forearmCtrl,
                                  howTo: 'Measure around the widest part of the forearm.',
                                  min: 10,
                                  max: 99,
                                  required: false,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _isSaving
                                      ? null
                                      : () => _save(isDraft: true),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor:
                                        AppColors.electricBlueBright,
                                    side: const BorderSide(
                                      color: AppColors.electricBlue,
                                    ),
                                    minimumSize: const Size.fromHeight(48),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text('Save Draft'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton(
                                  onPressed: _isSaving
                                      ? null
                                      : () => _save(isDraft: false),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.electricBlue,
                                    foregroundColor: AppColors.white,
                                    minimumSize: const Size.fromHeight(48),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: Text(
                                    _isSaving
                                        ? 'Saving...'
                                        : 'Save Measurements',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }

  Widget _sectionHeader(String code, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: AppColors.electricBlueBright, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                code,
                style: const TextStyle(
                  color: AppColors.electricBlueBright,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _textTile({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    required String hint,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardNavy,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.inputBorder.withValues(alpha: 0.75),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.electricBlueBright, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            style: const TextStyle(color: AppColors.white, fontSize: 14),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              hintText: hint,
              hintStyle: const TextStyle(
                color: AppColors.hintWhite,
                fontSize: 13,
              ),
              filled: true,
              fillColor: AppColors.inputFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Please enter $label' : null,
          ),
        ],
      ),
    );
  }

  Widget _genderTile() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardNavy,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.inputBorder.withValues(alpha: 0.75),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.wc_rounded,
                color: AppColors.electricBlueBright,
                size: 16,
              ),
              SizedBox(width: 6),
              Text(
                'Gender',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedGender,
            isExpanded: true,
            dropdownColor: AppColors.cardNavy,
            style: const TextStyle(color: AppColors.white, fontSize: 13.5),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              filled: true,
              fillColor: AppColors.inputFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            items: _genders
                .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedGender = v);
            },
          ),
        ],
      ),
    );
  }

  Widget _numTile({
    required String label,
    required String unit,
    required IconData icon,
    required TextEditingController controller,
    String? howTo,
    required double min,
    required double max,
    bool isInteger = false,
    bool required = true,
    String? invalidMsg,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardNavy,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.inputBorder.withValues(alpha: 0.75),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.electricBlueBright, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (howTo != null)
                InkWell(
                  onTap: () => _showInstruction(label, howTo),
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.mutedWhite,
                      size: 16,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: TextInputType.numberWithOptions(decimal: !isInteger),
            inputFormatters: [
              isInteger
                  ? FilteringTextInputFormatter.digitsOnly
                  : FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*$')),
            ],
            style: const TextStyle(color: AppColors.white, fontSize: 14),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              hintText: '0',
              hintStyle: const TextStyle(
                color: AppColors.hintWhite,
                fontSize: 13,
              ),
              suffixText: unit,
              suffixStyle: const TextStyle(
                color: AppColors.electricBlueBright,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
              filled: true,
              fillColor: AppColors.inputFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            validator: (val) {
              final raw = val?.trim() ?? '';
              if (raw.isEmpty) {
                return required ? (invalidMsg ?? 'Required') : null;
              }
              final parsed = isInteger
                  ? int.tryParse(raw)?.toDouble()
                  : double.tryParse(raw);
              if (parsed == null ||
                  parsed <= 0 ||
                  parsed < min ||
                  parsed > max) {
                return invalidMsg ?? 'Enter $min–$max';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}
