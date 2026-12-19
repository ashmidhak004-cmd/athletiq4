import 'package:material_ui/material_ui.dart';

import '../../models/athlete_profile_models.dart';
import '../../services/fitness_service.dart';
import '../../theme/app_colors.dart';

class FitnessIntroScreen extends StatefulWidget {
  const FitnessIntroScreen({super.key, required this.uid});

  final String uid;

  @override
  State<FitnessIntroScreen> createState() => _FitnessIntroScreenState();
}

class _FitnessIntroScreenState extends State<FitnessIntroScreen> {
  final _service = FitnessService();
  List<FitnessAssessmentRecord> _records = const [];
  bool _isLoading = true;
  String? _loadError;

  static const Map<String, List<Map<String, String>>> _categoryTests = {
    'Strength': [
      {'name': 'Push-up Test', 'unit': 'reps'},
      {'name': 'Squat Test', 'unit': 'reps'},
    ],
    'Power': [
      {'name': 'Standing Broad Jump', 'unit': 'cm'},
      {'name': 'Medicine Ball Throw', 'unit': 'm'},
    ],
    'Balance': [
      {'name': 'Stork Balance Test', 'unit': 'seconds'},
      {'name': 'Y-Balance Test', 'unit': 'cm'},
    ],
    'Reaction Time': [
      {'name': 'Ruler Drop Test', 'unit': 'seconds'},
      {'name': 'Reaction Light Test', 'unit': 'seconds'},
    ],
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final list = await _service.getAssessments(widget.uid);
      if (mounted) {
        setState(() {
          _records = list;
          _isLoading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadError = 'Unable to load fitness assessments: $error';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openCategorySheet(String category) async {
    final tests = _categoryTests[category] ?? const [];
    String selectedTest = tests.first['name']!;
    String selectedUnit = tests.first['unit']!;
    final resultCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardNavy,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '$category Assessment',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: selectedTest,
                      dropdownColor: AppColors.cardNavy,
                      style: const TextStyle(color: AppColors.white),
                      decoration: InputDecoration(
                        labelText: 'Select Test',
                        labelStyle: const TextStyle(
                          color: AppColors.mutedWhite,
                        ),
                        filled: true,
                        fillColor: AppColors.inputFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: tests
                          .map(
                            (t) => DropdownMenuItem(
                              value: t['name'],
                              child: Text(t['name']!),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        final match = tests.firstWhere((t) => t['name'] == val);
                        setModalState(() {
                          selectedTest = val;
                          selectedUnit = match['unit']!;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: resultCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(color: AppColors.white),
                      decoration: InputDecoration(
                        labelText: 'Result ($selectedUnit)',
                        labelStyle: const TextStyle(
                          color: AppColors.mutedWhite,
                        ),
                        filled: true,
                        fillColor: AppColors.inputFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) {
                        final parsed = double.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed < 0) {
                          return 'Enter a valid numeric result';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: notesCtrl,
                      style: const TextStyle(color: AppColors.white),
                      decoration: InputDecoration(
                        labelText: 'Notes (Optional)',
                        labelStyle: const TextStyle(
                          color: AppColors.mutedWhite,
                        ),
                        filled: true,
                        fillColor: AppColors.inputFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () async {
                        if (!(formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        await _service.saveAssessment(
                          FitnessAssessmentRecord(
                            uid: widget.uid,
                            category: category,
                            testName: selectedTest,
                            resultValue: double.parse(resultCtrl.text.trim()),
                            unit: selectedUnit,
                            notes: notesCtrl.text.trim().isEmpty
                                ? null
                                : notesCtrl.text.trim(),
                          ),
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        _load();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.electricBlue,
                        foregroundColor: AppColors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Save Assessment'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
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
        title: const Text('Discover Your Fitness'),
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
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Error loading fitness data',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _loadError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.mutedWhite,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _loadError = null;
                          });
                          _load();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.electricBlue,
                          foregroundColor: AppColors.white,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Retry Loading'),
                      ),
                    ],
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  ..._categoryTests.keys.map((cat) {
                    final catRecords = _records
                        .where((r) => r.category == cat)
                        .toList();
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardNavy,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.inputBorder.withValues(alpha: 0.75),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cat,
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  catRecords.isEmpty
                                      ? 'Not Started • 0 tests recorded'
                                      : '${catRecords.length} test(s) • Latest: ${catRecords.last.testName} (${catRecords.last.resultValue} ${catRecords.last.unit})',
                                  style: const TextStyle(
                                    color: AppColors.mutedWhite,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () => _openCategorySheet(cat),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.electricBlue,
                              foregroundColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(catRecords.isEmpty ? 'Start' : 'Add'),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
      ),
    );
  }
}
