import 'package:material_ui/material_ui.dart';

import '../../models/athlete_profile_models.dart';
import '../../services/anthropometric_service.dart';
import '../../theme/app_colors.dart';
import 'anthropometric_steps_screen.dart';

class AnthropometricSummaryScreen extends StatefulWidget {
  const AnthropometricSummaryScreen({
    super.key,
    required this.uid,
    required this.profile,
  });

  final String uid;
  final AnthropometricProfile profile;

  @override
  State<AnthropometricSummaryScreen> createState() =>
      _AnthropometricSummaryScreenState();
}

class _AnthropometricSummaryScreenState
    extends State<AnthropometricSummaryScreen> {
  final _service = AnthropometricService();
  List<AnthropometricProfile> _history = const [];
  String? _historyError;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final list = await _service.getHistory(widget.uid);
      if (mounted) {
        setState(() {
          _history = list;
          _historyError = null;
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _historyError = 'Unable to load measurement history: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: const Text('Anthropometric Summary'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.darkNavy, AppColors.navySurface],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _sectionCard('Athlete Information', [
              _row('Athlete Name', p.athleteName),
              _row('Age', '${p.age} Years'),
              _row('Gender', p.gender),
            ]),
            const SizedBox(height: 12),
            _sectionCard('Basic Body Measurements', [
              _row('Height', '${p.heightCm.toStringAsFixed(1)} cm'),
              _row('Weight', '${p.weightKg.toStringAsFixed(1)} kg'),
              _row('BMI', p.bmi.toStringAsFixed(2)),
              _row('Sitting Height', '${p.sittingHeightCm.toStringAsFixed(1)} cm'),
            ]),
            const SizedBox(height: 12),
            _sectionCard('Limb Measurements', [
              _row('Arm Span', '${p.armSpanCm.toStringAsFixed(1)} cm'),
              _row('Arm Length', '${p.armLengthCm.toStringAsFixed(1)} cm'),
              _row('Leg Length', '${p.legLengthCm.toStringAsFixed(1)} cm'),
            ]),
            const SizedBox(height: 12),
            _sectionCard('Body Circumference', [
              _row('Chest', _fmt(p.chestCircumferenceCm)),
              _row('Waist', _fmt(p.waistCircumferenceCm)),
              _row('Hip', _fmt(p.hipCircumferenceCm)),
              _row('Thigh', _fmt(p.thighCircumferenceCm)),
              _row('Calf', _fmt(p.calfCircumferenceCm)),
              _row('Biceps', _fmt(p.bicepsCircumferenceCm)),
              _row('Forearm', _fmt(p.forearmCircumferenceCm)),
            ]),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => AnthropometricStepsScreen(
                      uid: widget.uid,
                      existingProfile: p,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricBlue,
                foregroundColor: AppColors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Edit Measurements'),
            ),
            if (_history.length > 1) ...[
              const SizedBox(height: 20),
              const Text(
                'Previous Measurements',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              ..._history.map(
                (item) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardNavy,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Text(
                    'Height: ${item.heightCm} cm • Weight: ${item.weightKg} kg • BMI: ${item.bmi}',
                    style: const TextStyle(color: AppColors.mutedWhite, fontSize: 13),
                  ),
                ),
              ),
            ],
            if (_historyError != null) ...[
              const SizedBox(height: 12),
              Text(
                _historyError!,
                style: const TextStyle(color: AppColors.errorRed, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _fmt(double? v) => v == null ? '—' : '${v.toStringAsFixed(1)} cm';

  Widget _sectionCard(String title, List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardNavy,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.inputBorder.withValues(alpha: 0.75)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.electricBlueBright,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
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
          Text(label, style: const TextStyle(color: AppColors.mutedWhite, fontSize: 14)),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
