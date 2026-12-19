import 'package:material_ui/material_ui.dart';

import '../../models/athlete_profile_models.dart';
import '../../services/performance_service.dart';
import '../../theme/app_colors.dart';

class PerformanceProfileScreen extends StatefulWidget {
  const PerformanceProfileScreen({super.key, required this.uid});

  final String uid;

  @override
  State<PerformanceProfileScreen> createState() =>
      _PerformanceProfileScreenState();
}

class _PerformanceProfileScreenState extends State<PerformanceProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = PerformanceService();

  static const List<String> _events = [
    '100 m Sprint',
    '200 m Sprint',
    '400 m Sprint',
    'Middle Distance',
    'Long Jump',
    'High Jump',
    'Javelin Throw',
    'Shot Put',
    'Other Athletics Events',
  ];

  String _primaryEvent = '100 m Sprint';
  final List<String> _secondaryEvents = [];
  final _pbCtrl = TextEditingController();
  final _latestCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _expCtrl = TextEditingController();
  String _unit = 's';
  bool _isLoading = true;
  bool _isSaving = false;
  String _existingId = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pbCtrl.dispose();
    _latestCtrl.dispose();
    _targetCtrl.dispose();
    _expCtrl.dispose();
    super.dispose();
  }

  String _unitForEvent(String event) {
    if (event.contains('Jump') ||
        event.contains('Throw') ||
        event.contains('Put')) {
      return 'm';
    }
    return 's';
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final existing = await _service.getLatestPerformance(widget.uid);
      if (existing != null && mounted) {
        _existingId = existing.id;
        _primaryEvent = _events.contains(existing.primaryEvent)
            ? existing.primaryEvent
            : _events.first;
        _secondaryEvents
          ..clear()
          ..addAll(existing.secondaryEvents);
        _unit = existing.unit;
        if (existing.personalBest != null) {
          _pbCtrl.text = '${existing.personalBest}';
        }
        if (existing.latestPerformance != null) {
          _latestCtrl.text = '${existing.latestPerformance}';
        }
        if (existing.targetPerformance != null) {
          _targetCtrl.text = '${existing.targetPerformance}';
        }
        if (existing.trainingExperience != null) {
          _expCtrl.text = existing.trainingExperience!;
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to load event profile: $error'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    try {
      await _service.savePerformance(
        EventPerformanceProfile(
          id: _existingId,
          uid: widget.uid,
          primaryEvent: _primaryEvent,
          secondaryEvents: List<String>.from(_secondaryEvents),
          personalBest: _pbCtrl.text.trim().isEmpty
              ? null
              : double.tryParse(_pbCtrl.text.trim()),
          latestPerformance: _latestCtrl.text.trim().isEmpty
              ? null
              : double.tryParse(_latestCtrl.text.trim()),
          targetPerformance: _targetCtrl.text.trim().isEmpty
              ? null
              : double.tryParse(_targetCtrl.text.trim()),
          unit: _unit,
          trainingExperience: _expCtrl.text.trim().isEmpty
              ? null
              : _expCtrl.text.trim(),
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event & performance profile saved.'),
          backgroundColor: AppColors.electricBlue,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save performance profile: $e'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: const Text('Event & Performance Profile'),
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
            : Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _primaryEvent,
                      dropdownColor: AppColors.cardNavy,
                      style: const TextStyle(color: AppColors.white),
                      decoration: InputDecoration(
                        labelText: 'Primary Event',
                        labelStyle: const TextStyle(
                          color: AppColors.mutedWhite,
                        ),
                        filled: true,
                        fillColor: AppColors.inputFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: _events
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        setState(() {
                          _primaryEvent = val;
                          _unit = _unitForEvent(val);
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    _numField('Personal Best ($_unit) — Optional', _pbCtrl),
                    const SizedBox(height: 12),
                    _numField(
                      'Latest Performance ($_unit) — Optional',
                      _latestCtrl,
                    ),
                    const SizedBox(height: 12),
                    _numField(
                      'Target Performance ($_unit) — Optional',
                      _targetCtrl,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _expCtrl,
                      style: const TextStyle(color: AppColors.white),
                      decoration: InputDecoration(
                        labelText: 'Training Experience (Optional)',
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
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.electricBlue,
                        foregroundColor: AppColors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _isSaving ? 'Saving...' : 'Save Performance Profile',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _numField(String label, TextEditingController ctrl) {
    return TextFormField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: AppColors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.mutedWhite),
        filled: true,
        fillColor: AppColors.inputFill,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
