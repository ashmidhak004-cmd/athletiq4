import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class MovementAnalysisModuleScreen extends StatelessWidget {
  const MovementAnalysisModuleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        title: const Text('Movement Analysis'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 230,
            decoration: BoxDecoration(
              color: AppColors.cardNavy,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.inputBorder),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.videocam_rounded,
                  size: 62,
                  color: AppColors.electricBlueBright,
                ),
                SizedBox(height: 12),
                Text(
                  'Ready for exercise video analysis',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Video upload will be available after backend integration.',
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.upload_rounded),
                  label: const Text('Upload Video'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.electricBlue,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Video recording will be available after camera integration.',
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.videocam_rounded),
                  label: const Text('Record'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.electricBlueBright,
                    side: const BorderSide(color: AppColors.electricBlue),
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Recent Analysis',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardNavy,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.inputBorder),
            ),
            child: const Text(
              'No movement analysis results saved yet.',
              style: TextStyle(color: AppColors.mutedWhite),
            ),
          ),
        ],
      ),
    );
  }
}
