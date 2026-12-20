import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/athlete_profile_models.dart';
import '../../services/fitness_service.dart';
import '../../theme/app_colors.dart';
import 'fitness_knowledge_data.dart';

/// Displays the calculated assessment result, feedback, and saves to Firestore.
class FitnessResultScreen extends StatefulWidget {
  const FitnessResultScreen({
    super.key,
    required this.uid,
    required this.spec,
    this.exercise,
    required this.resultValue,
    required this.unit,
    required this.calibrated,
    required this.assessmentSource,
    required this.feedback,
    this.secondaryMetrics,
  });

  final String uid;
  final FitnessTestSpec spec;
  final StrengthExerciseSpec? exercise;
  final double resultValue;
  final String unit;
  final bool calibrated;
  final String assessmentSource;
  final List<String> feedback;
  final Map<String, dynamic>? secondaryMetrics;

  @override
  State<FitnessResultScreen> createState() => _FitnessResultScreenState();
}

class _FitnessResultScreenState extends State<FitnessResultScreen> {
  final FitnessService _service = FitnessService();
  final TextEditingController _notesCtrl = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final testName = widget.exercise != null
        ? '1RM – ${widget.exercise!.name}'
        : widget.spec.name;

    try {
      await _service.saveAssessment(
        FitnessAssessmentRecord(
          uid: widget.uid,
          category: widget.spec.category,
          testName: testName,
          resultValue: widget.resultValue,
          unit: widget.unit,
          notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          exerciseId: widget.exercise?.id,
          calibrationUsed: widget.calibrated,
          secondaryMetrics: widget.secondaryMetrics,
          feedback: widget.feedback,
          assessmentSource: widget.assessmentSource,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Assessment saved to your AthletiQ profile.'),
            backgroundColor: AppColors.electricBlue,
          ),
        );
      var popped = 0;
      Navigator.of(context).popUntil((route) => route.isFirst || popped++ >= 3);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'permission-denied'
                ? 'Please ensure you are signed in to your account to save.'
                : 'Could not save assessment (${e.code}). Please try again.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save assessment right now. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedValue = widget.unit == 'catches'
        ? widget.resultValue.round().toString()
        : widget.resultValue.toStringAsFixed(1);

    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: const Text('Assessment Summary'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.darkNavy, AppColors.navySurface],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.cardNavy,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.electricBlue.withValues(alpha: 0.8),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            widget.exercise != null
                                ? '${widget.exercise!.muscleGroup} – ${widget.exercise!.name}'
                                : widget.spec.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.electricBlueBright,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                formattedValue,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 48,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.unit,
                                style: const TextStyle(
                                  color: AppColors.electricBlueBright,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              _Badge(
                                label: widget.calibrated
                                    ? 'Calibrated / Verified'
                                    : 'Uncalibrated',
                                color: widget.calibrated
                                    ? AppColors.electricBlue
                                    : const Color(0xFFFFB74D),
                              ),
                              _Badge(
                                label: widget.assessmentSource,
                                color: AppColors.inputBorder,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (widget.secondaryMetrics != null &&
                        widget.secondaryMetrics!.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardNavy,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.inputBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Measurement Breakdown',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...widget.secondaryMetrics!.entries.map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _humanizeKey(e.key),
                                      style: const TextStyle(
                                        color: AppColors.mutedWhite,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    Flexible(
                                      child: Text(
                                        '${e.value}',
                                        textAlign: TextAlign.right,
                                        style: const TextStyle(
                                          color: AppColors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardNavy,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Performance Feedback',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...widget.feedback.map(
                            (line) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    '•  ',
                                    style: TextStyle(
                                      color: AppColors.electricBlueBright,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      line,
                                      style: const TextStyle(
                                        color: AppColors.mutedWhite,
                                        fontSize: 13.5,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _notesCtrl,
                      maxLines: 2,
                      style: const TextStyle(color: AppColors.white),
                      decoration: InputDecoration(
                        labelText: 'Session Notes (Optional)',
                        hintText: 'Warm-up, footwear, surface, or technique cues',
                        hintStyle: const TextStyle(color: AppColors.hintWhite),
                        labelStyle: const TextStyle(
                          color: AppColors.mutedWhite,
                        ),
                        filled: true,
                        fillColor: AppColors.inputFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.electricBlue,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : const Icon(Icons.save_rounded),
                    label: Text(
                      _isSaving ? 'Saving...' : 'Save Assessment',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _humanizeKey(String raw) {
    final cleaned = raw.replaceAll('_', ' ');
    if (cleaned.isEmpty) return raw;
    return cleaned[0].toUpperCase() + cleaned.substring(1);
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
