import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class InjuryRecoveryModuleScreen extends StatelessWidget {
  const InjuryRecoveryModuleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        title: const Text('Injury & Recovery'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _card(
            'Recovery Status',
            'No active injury recorded',
            Icons.health_and_safety_rounded,
            'Add an injury profile to track recovery.',
          ),
          const SizedBox(height: 14),
          _card(
            'Recovery Progress',
            '—',
            Icons.monitor_heart_rounded,
            'Recovery records and milestones will appear here.',
          ),
          const SizedBox(height: 14),
          _card(
            'Injury History',
            'No records',
            Icons.history_rounded,
            'Add previous injuries, diagnosis and return-to-play notes.',
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Injury profile entry is ready for future data integration.',
                ),
              ),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Injury Profile'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.electricBlue,
              foregroundColor: AppColors.white,
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(String title, String value, IconData icon, String description) {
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
              Icon(icon, color: AppColors.electricBlueBright),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(value, style: const TextStyle(color: AppColors.mutedWhite)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(color: AppColors.mutedWhite, height: 1.4),
          ),
        ],
      ),
    );
  }
}
