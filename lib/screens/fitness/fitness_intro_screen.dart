import 'package:material_ui/material_ui.dart';

import '../../models/athlete_profile_models.dart';
import '../../services/fitness_service.dart';
import '../../theme/app_colors.dart';
import 'fitness_history_screen.dart';
import 'fitness_instructions_screen.dart';
import 'fitness_knowledge_data.dart';

/// Fitness Assessment Test Selection Screen listing all 6 components.
class FitnessIntroScreen extends StatefulWidget {
  const FitnessIntroScreen({super.key, required this.uid});

  final String uid;

  @override
  State<FitnessIntroScreen> createState() => _FitnessIntroScreenState();
}

class _FitnessIntroScreenState extends State<FitnessIntroScreen> {
  final FitnessService _service = FitnessService();
  List<FitnessAssessmentRecord> _records = const [];
  bool _isLoading = true;
  String? _loadNotice;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadNotice = null;
    });
    try {
      final list = await _service.getAssessments(widget.uid);
      if (mounted) {
        setState(() {
          _records = list;
          _isLoading = false;
        });
      }
    } catch (error) {
      debugPrint('Unable to load fitness assessments: $error');
      if (mounted) {
        setState(() {
          _loadNotice =
              'Could not load previous results right now. You can still start any assessment.';
          _isLoading = false;
        });
      }
    }
  }

  List<FitnessAssessmentRecord> _recordsFor(String category) {
    return _records.where((r) => r.category == category).toList();
  }

  Future<void> _openInstructions(FitnessTestSpec spec) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FitnessInstructionsScreen(
          uid: widget.uid,
          spec: spec,
        ),
      ),
    );
    _load();
  }

  Future<void> _openHistory() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FitnessHistoryScreen(uid: widget.uid),
      ),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final completedCategories = _records
        .map((r) => r.category)
        .where((c) => FitnessKnowledgeData.assessments.any((a) => a.category == c))
        .toSet()
        .length;

    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: const Text('Fitness Assessment'),
        actions: [
          IconButton(
            tooltip: 'Assessment History',
            onPressed: _openHistory,
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.darkNavy, AppColors.navySurface],
          ),
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.electricBlueBright,
                ),
              )
            : RefreshIndicator(
                onRefresh: _load,
                color: AppColors.electricBlueBright,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.cardNavy,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.electricBlue.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.electricBlue.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.analytics_outlined,
                              color: AppColors.electricBlueBright,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'AI-Guided Field Athletics Testing',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$completedCategories of 6 components completed',
                                  style: const TextStyle(
                                    color: AppColors.electricBlueBright,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_loadNotice != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.cardNavy,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.inputBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              color: AppColors.electricBlueBright,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _loadNotice!,
                                style: const TextStyle(
                                  color: AppColors.mutedWhite,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _load,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    ...FitnessKnowledgeData.assessments.map((spec) {
                      final catRecords = _recordsFor(spec.category);
                      final hasResult = catRecords.isNotEmpty;
                      final latestText = !hasResult
                          ? 'Not Started • Tap to view instructions'
                          : spec.id == 'one_rm'
                          ? '${catRecords.length}/6 exercise(s) logged'
                          : 'Latest: ${catRecords.first.resultValue} ${catRecords.first.unit}';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.cardNavy,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: hasResult
                                ? AppColors.electricBlue.withValues(alpha: 0.6)
                                : AppColors.inputBorder.withValues(alpha: 0.75),
                          ),
                        ),
                        child: InkWell(
                          onTap: () => _openInstructions(spec),
                          borderRadius: BorderRadius.circular(18),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: AppColors.inputFill,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.inputBorder,
                                    ),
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
                                      const SizedBox(height: 2),
                                      Text(
                                        spec.name,
                                        style: const TextStyle(
                                          color: AppColors.white,
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        latestText,
                                        style: const TextStyle(
                                          color: AppColors.mutedWhite,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.mutedWhite,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
      ),
    );
  }
}
