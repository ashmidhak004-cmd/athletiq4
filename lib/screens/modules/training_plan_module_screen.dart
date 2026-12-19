import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class TrainingPlanModuleScreen extends StatelessWidget {
  const TrainingPlanModuleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        title: const Text('Training Plan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          _PlanCard('Microcycle', '1 week', [
            'Jump technique',
            'Strength fundamentals',
            'Active recovery',
          ], Icons.calendar_view_week_rounded),
          SizedBox(height: 14),
          _PlanCard('Mesocycle', '2 months', [
            'Power development',
            'Technique refinement',
            'Competition preparation',
          ], Icons.timeline_rounded),
          SizedBox(height: 14),
          _PlanCard('Macrocycle', 'Long-term', [
            'Development block',
            'Pre-season',
            'Competition season',
          ], Icons.insights_rounded),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard(this.title, this.period, this.items, this.icon);
  final String title;
  final String period;
  final List<String> items;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.electricBlueBright),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(period, style: const TextStyle(color: AppColors.mutedWhite)),
            ],
          ),
          const SizedBox(height: 14),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: AppColors.electricBlueBright,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(color: AppColors.mutedWhite),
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
