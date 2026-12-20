import 'package:material_ui/material_ui.dart';

import '../../models/athlete_profile_models.dart';
import '../../services/fitness_service.dart';
import '../../theme/app_colors.dart';

/// Displays previously saved fitness assessments and attempt history for the athlete.
class FitnessHistoryScreen extends StatefulWidget {
  const FitnessHistoryScreen({super.key, required this.uid});

  final String uid;

  @override
  State<FitnessHistoryScreen> createState() => _FitnessHistoryScreenState();
}

class _FitnessHistoryScreenState extends State<FitnessHistoryScreen> {
  final FitnessService _service = FitnessService();
  List<FitnessAssessmentRecord> _latest = const [];
  bool _isLoading = true;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _notice = null;
    });
    try {
      final list = await _service.getAssessments(widget.uid);
      list.sort((a, b) {
        final at = a.assessedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bt = b.assessedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bt.compareTo(at);
      });
      if (mounted) {
        setState(() {
          _latest = list;
          _isLoading = false;
        });
      }
    } catch (error) {
      debugPrint('Unable to load fitness history: $error');
      if (mounted) {
        setState(() {
          _notice = 'Could not load saved assessment history right now.';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAttemptHistory(FitnessAssessmentRecord record) async {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardNavy,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return FutureBuilder<List<FitnessAssessmentRecord>>(
          future: _service.getAssessmentHistory(
            widget.uid,
            docId: record.id,
          ),
          builder: (context, snapshot) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${record.testName} – History',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (snapshot.connectionState != ConnectionState.done)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (snapshot.hasError ||
                        (snapshot.data?.isEmpty ?? true))
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          'No additional historical attempts found yet.',
                          style: TextStyle(color: AppColors.mutedWhite),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 360),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: snapshot.data!.length,
                          separatorBuilder: (_, _) => const Divider(
                            color: AppColors.inputBorder,
                            height: 12,
                          ),
                          itemBuilder: (_, index) {
                            final item = snapshot.data![index];
                            return Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${item.resultValue} ${item.unit}',
                                        style: const TextStyle(
                                          color: AppColors.electricBlueBright,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      if (item.assessedAt != null)
                                        Text(
                                          _formatDate(item.assessedAt!),
                                          style: const TextStyle(
                                            color: AppColors.hintWhite,
                                            fontSize: 12,
                                          ),
                                        ),
                                      if (item.notes != null &&
                                          item.notes!.trim().isNotEmpty)
                                        Text(
                                          item.notes!,
                                          style: const TextStyle(
                                            color: AppColors.mutedWhite,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (item.calibrationUsed == false)
                                  const Chip(
                                    label: Text('Uncalibrated'),
                                    visualDensity: VisualDensity.compact,
                                  ),
                              ],
                            );
                          },
                        ),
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

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final y = local.year;
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$d/$m/$y • $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: const Text('Assessment History'),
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
            : RefreshIndicator(
                onRefresh: _load,
                child: _latest.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          const SizedBox(height: 60),
                          const Icon(
                            Icons.history_toggle_off_rounded,
                            color: AppColors.hintWhite,
                            size: 56,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _notice ?? 'No assessments saved yet.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.mutedWhite,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: _latest.length,
                        itemBuilder: (_, index) {
                          final rec = _latest[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AppColors.cardNavy,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.inputBorder),
                            ),
                            child: ListTile(
                              onTap: () => _openAttemptHistory(rec),
                              contentPadding: const EdgeInsets.all(16),
                              title: Text(
                                rec.testName,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                [
                                  rec.category,
                                  if (rec.assessedAt != null)
                                    _formatDate(rec.assessedAt!),
                                ].join(' • '),
                                style: const TextStyle(
                                  color: AppColors.mutedWhite,
                                  fontSize: 12.5,
                                ),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${rec.resultValue} ${rec.unit}',
                                    style: const TextStyle(
                                      color: AppColors.electricBlueBright,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const Text(
                                    'View history',
                                    style: TextStyle(
                                      color: AppColors.hintWhite,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
      ),
    );
  }
}
