import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import 'fitness_camera_screen.dart';
import 'fitness_knowledge_data.dart';

/// Instructions, demonstration, positioning, and safety screen for each test.
class FitnessInstructionsScreen extends StatefulWidget {
  const FitnessInstructionsScreen({
    super.key,
    required this.uid,
    required this.spec,
  });

  final String uid;
  final FitnessTestSpec spec;

  @override
  State<FitnessInstructionsScreen> createState() =>
      _FitnessInstructionsScreenState();
}

class _FitnessInstructionsScreenState extends State<FitnessInstructionsScreen> {
  StrengthExerciseSpec? _selectedExercise;

  @override
  void initState() {
    super.initState();
    if (widget.spec.id == 'one_rm') {
      _selectedExercise = FitnessKnowledgeData.strengthExercises.first;
    }
  }

  void _startAssessment() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FitnessCameraScreen(
          uid: widget.uid,
          spec: widget.spec,
          exercise: _selectedExercise,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    final exercise = _selectedExercise;
    final isOneRm = spec.id == 'one_rm';

    final equipment = isOneRm && exercise != null
        ? exercise.equipment
        : spec.equipment;
    final cameraPlacement = isOneRm && exercise != null
        ? exercise.cameraPlacement
        : spec.cameraPlacement;
    final startPos = isOneRm && exercise != null
        ? exercise.startingPosition
        : spec.startingPosition;
    final endPos = isOneRm && exercise != null
        ? exercise.endingPosition
        : spec.endingPosition;
    final steps = isOneRm && exercise != null ? exercise.steps : spec.steps;
    final safety = isOneRm && exercise != null
        ? exercise.safetyPrecautions
        : spec.safetyPrecautions;
    final refs = isOneRm && exercise != null
        ? exercise.references
        : spec.references;

    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: Text(spec.shortName),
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
                    _HeaderBanner(spec: spec, exercise: exercise),
                    if (isOneRm) ...[
                      const SizedBox(height: 16),
                      _buildExerciseSelector(),
                    ],
                    const SizedBox(height: 16),
                    _DemonstrationCard(
                      testId: spec.id,
                      exerciseId: exercise?.id,
                      startPos: startPos,
                      endPos: endPos,
                    ),
                    const SizedBox(height: 14),
                    _InfoCard(
                      title: 'Step-by-Step Procedure',
                      icon: Icons.format_list_numbered_rounded,
                      child: Column(
                        children: [
                          for (var i = 0; i < steps.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.electricBlue
                                          .withValues(alpha: 0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${i + 1}',
                                      style: const TextStyle(
                                        color: AppColors.electricBlueBright,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      steps[i],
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
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _InfoCard(
                      title: 'Required Equipment',
                      icon: Icons.handyman_outlined,
                      child: _BulletList(items: equipment),
                    ),
                    const SizedBox(height: 14),
                    _InfoCard(
                      title: 'Camera & Body Positioning',
                      icon: Icons.videocam_outlined,
                      child: Text(
                        cameraPlacement,
                        style: const TextStyle(
                          color: AppColors.mutedWhite,
                          fontSize: 13.5,
                          height: 1.45,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _InfoCard(
                      title: 'Scoring & Calibration',
                      icon: Icons.straighten_rounded,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            spec.scoringMethod,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            spec.calibrationNote,
                            style: const TextStyle(
                              color: AppColors.electricBlueBright,
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _InfoCard(
                      title: 'Safety Precautions',
                      icon: Icons.health_and_safety_outlined,
                      accentColor: const Color(0xFFFFB74D),
                      child: _BulletList(items: safety),
                    ),
                    const SizedBox(height: 14),
                    _InfoCard(
                      title: 'Biomechanics & References',
                      icon: Icons.menu_book_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            spec.biomechanics,
                            style: const TextStyle(
                              color: AppColors.mutedWhite,
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...refs.map(
                            (r) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                '• $r',
                                style: const TextStyle(
                                  color: AppColors.hintWhite,
                                  fontSize: 12,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ),
                        ],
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
                    onPressed: _startAssessment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.electricBlue,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: Text(
                      isOneRm && exercise != null
                          ? 'Start ${exercise.name} Assessment'
                          : 'Start Assessment',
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

  Widget _buildExerciseSelector() {
    return Container(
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
            'Select Strength Exercise (6 Options)',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: FitnessKnowledgeData.strengthExercises.map((ex) {
              final selected = _selectedExercise?.id == ex.id;
              return ChoiceChip(
                label: Text('${ex.muscleGroup} – ${ex.name}'),
                selected: selected,
                onSelected: (_) => setState(() => _selectedExercise = ex),
                selectedColor: AppColors.electricBlue,
                backgroundColor: AppColors.inputFill,
                labelStyle: TextStyle(
                  color: selected ? AppColors.white : AppColors.mutedWhite,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 12.5,
                ),
                side: BorderSide(
                  color: selected
                      ? AppColors.electricBlue
                      : AppColors.inputBorder,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _HeaderBanner extends StatelessWidget {
  const _HeaderBanner({required this.spec, this.exercise});

  final FitnessTestSpec spec;
  final StrengthExerciseSpec? exercise;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardNavy,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.electricBlue.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.electricBlue.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  spec.icon,
                  color: AppColors.electricBlueBright,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      spec.category.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.electricBlueBright,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(
                      exercise != null
                          ? '${exercise!.muscleGroup} – ${exercise!.name}'
                          : spec.name,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            exercise?.summary ?? spec.summary,
            style: const TextStyle(
              color: AppColors.mutedWhite,
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _DemonstrationCard extends StatefulWidget {
  const _DemonstrationCard({
    required this.testId,
    this.exerciseId,
    required this.startPos,
    required this.endPos,
  });

  final String testId;
  final String? exerciseId;
  final String startPos;
  final String endPos;

  @override
  State<_DemonstrationCard> createState() => _DemonstrationCardState();
}

class _DemonstrationCardState extends State<_DemonstrationCard> {
  bool _showEndPhase = false;

  @override
  Widget build(BuildContext context) {
    final icon = switch (widget.testId) {
      'vertical_jump' =>
        _showEndPhase ? Icons.flight_takeoff_rounded : Icons.accessibility_rounded,
      'sit_and_reach' =>
        _showEndPhase ? Icons.airline_seat_legroom_extra_rounded : Icons.airline_seat_recline_normal_rounded,
      'ruler_drop' =>
        _showEndPhase ? Icons.pan_tool_rounded : Icons.straighten_rounded,
      'y_balance' =>
        _showEndPhase ? Icons.directions_run_rounded : Icons.balance_rounded,
      'wall_toss' =>
        _showEndPhase ? Icons.sports_baseball_rounded : Icons.front_hand_outlined,
      _ =>
        _showEndPhase ? Icons.fitness_center_rounded : Icons.accessibility_new_rounded,
    };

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
          Row(
            children: [
              const Icon(
                Icons.play_circle_outline_rounded,
                color: AppColors.electricBlueBright,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Position Demonstration',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _showEndPhase = !_showEndPhase),
                child: Text(
                  _showEndPhase ? 'View Start' : 'View End',
                  style: const TextStyle(color: AppColors.electricBlueBright),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Container(
              key: ValueKey<bool>(_showEndPhase),
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.electricBlue.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.electricBlue.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      icon,
                      color: AppColors.electricBlueBright,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _showEndPhase
                              ? 'ENDING / ACTION POSITION'
                              : 'STARTING POSITION',
                          style: const TextStyle(
                            color: AppColors.electricBlueBright,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _showEndPhase ? widget.endPos : widget.startPos,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 13.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.icon,
    required this.child,
    this.accentColor = AppColors.electricBlueBright,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardNavy,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (item) => Padding(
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
                      item,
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
          )
          .toList(),
    );
  }
}
