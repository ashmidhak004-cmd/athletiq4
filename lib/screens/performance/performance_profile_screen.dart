import 'package:cloud_firestore/cloud_firestore.dart';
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

  static const List<String> _jumpingEvents = [
    'Long Jump',
    'High Jump',
    'Triple Jump',
    'Pole Vault',
  ];

  static const List<String> _throwingEvents = [
    'Shot Put',
    'Discus Throw',
    'Javelin Throw',
    'Hammer Throw',
  ];

  static const List<String> _events = [
    ..._jumpingEvents,
    ..._throwingEvents,
  ];

  String _primaryEvent = 'Long Jump';
  final List<String> _secondaryEvents = [];
  final _pbCtrl = TextEditingController();
  final _latestCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _expCtrl = TextEditingController();
  String _unit = 'm';
  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadNotice;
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
    if (event == 'High Jump') {
      return 'cm';
    }
    return 'm';
  }

  String _hintForEvent(String event) {
    switch (event) {
      case 'Long Jump':
        return 'e.g. 6.45';
      case 'High Jump':
        return 'e.g. 185';
      case 'Triple Jump':
        return 'e.g. 13.80';
      case 'Pole Vault':
        return 'e.g. 4.20';
      case 'Shot Put':
        return 'e.g. 14.50';
      case 'Discus Throw':
        return 'e.g. 46.20';
      case 'Javelin Throw':
        return 'e.g. 58.40';
      case 'Hammer Throw':
        return 'e.g. 52.10';
      default:
        return 'Enter measurement';
    }
  }

  List<DropdownMenuItem<String>> _buildEventMenuItems() {
    return [
      const DropdownMenuItem<String>(
        enabled: false,
        value: '__header_jumping__',
        child: Text(
          'JUMPING EVENTS',
          style: TextStyle(
            color: AppColors.electricBlueBright,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
          ),
        ),
      ),
      ..._jumpingEvents.map(
        (event) => DropdownMenuItem<String>(
          value: event,
          child: Text(event),
        ),
      ),
      const DropdownMenuItem<String>(
        enabled: false,
        value: '__header_throwing__',
        child: Text(
          'THROWING EVENTS',
          style: TextStyle(
            color: AppColors.electricBlueBright,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
          ),
        ),
      ),
      ..._throwingEvents.map(
        (event) => DropdownMenuItem<String>(
          value: event,
          child: Text(event),
        ),
      ),
    ];
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadNotice = null;
    });
    try {
      final existing = await _service.getLatestPerformance(widget.uid);
      if (existing != null && mounted) {
        _existingId = existing.id;
        final isValidFieldEvent = _events.contains(existing.primaryEvent);

        _primaryEvent = isValidFieldEvent ? existing.primaryEvent : 'Long Jump';
        _secondaryEvents
          ..clear()
          ..addAll(
            existing.secondaryEvents.where(
              (event) => _events.contains(event) && event != _primaryEvent,
            ),
          );

        if (isValidFieldEvent) {
          _unit = _primaryEvent == 'High Jump' &&
                  (existing.unit == 'cm' || existing.unit == 'm')
              ? existing.unit
              : _unitForEvent(_primaryEvent);

          if (existing.personalBest != null) {
            _pbCtrl.text = '${existing.personalBest}';
          }
          if (existing.latestPerformance != null) {
            _latestCtrl.text = '${existing.latestPerformance}';
          }
          if (existing.targetPerformance != null) {
            _targetCtrl.text = '${existing.targetPerformance}';
          }
        } else {
          // Do not carry over legacy track times (seconds) into field metrics.
          _unit = _unitForEvent(_primaryEvent);
        }

        if (existing.trainingExperience != null) {
          _expCtrl.text = existing.trainingExperience!;
        }
      }
    } on FirebaseException catch (error) {
      debugPrint('Unable to load event profile [${error.code}]: ${error.message}');
      if (mounted) {
        _loadNotice = error.code == 'unauthenticated'
            ? 'Please sign in again to load your saved event profile.'
            : 'Could not load your saved event details right now. You can still enter and save your profile.';
      }
    } catch (error) {
      debugPrint('Unable to load event profile: $error');
      if (mounted) {
        _loadNotice =
            'Could not load your saved event details right now. You can still enter and save your profile.';
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    try {
      final unitToSave =
          _primaryEvent == 'High Jump' && (_unit == 'cm' || _unit == 'm')
              ? _unit
              : _unitForEvent(_primaryEvent);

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
          unit: unitToSave,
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
    } on FirebaseException catch (e) {
      debugPrint('Failed to save performance profile [${e.code}]: ${e.message}');
      if (!mounted) return;
      setState(() => _isSaving = false);
      final message = switch (e.code) {
        'unauthenticated' =>
          'Please sign in again to save your event profile.',
        'permission-denied' =>
          'Unable to save right now. Please make sure you are signed in to your account and try again.',
        'unavailable' =>
          'Network unavailable. Please check your connection and try again.',
        _ => e.message?.trim().isNotEmpty == true
            ? e.message!
            : 'Unable to save performance profile. Please try again.',
      };
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      debugPrint('Failed to save performance profile: $e');
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to save performance profile. Please try again.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final unitName = _unit == 'cm' ? 'centimetres (cm)' : 'metres (m)';
    final hint = _hintForEvent(_primaryEvent);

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
                    if (_loadNotice != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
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
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _loadNotice!,
                                style: const TextStyle(
                                  color: AppColors.mutedWhite,
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _load,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.electricBlueBright,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    DropdownButtonFormField<String>(
                      initialValue: _primaryEvent,
                      dropdownColor: AppColors.cardNavy,
                      style: const TextStyle(color: AppColors.white),
                      decoration: InputDecoration(
                        labelText: 'Primary Field Event',
                        labelStyle: const TextStyle(
                          color: AppColors.mutedWhite,
                        ),
                        filled: true,
                        fillColor: AppColors.inputFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      selectedItemBuilder: (context) {
                        return _buildEventMenuItems()
                            .map((item) => item.child)
                            .toList();
                      },
                      items: _buildEventMenuItems(),
                      onChanged: (val) {
                        if (val == null || !_events.contains(val)) return;
                        setState(() {
                          _primaryEvent = val;
                          _secondaryEvents.remove(val);
                          _unit = _unitForEvent(val);
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Measured in $unitName',
                      style: const TextStyle(
                        color: AppColors.electricBlueBright,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _numField(
                      label: 'Personal Best ($_unit) — Optional',
                      hint: hint,
                      ctrl: _pbCtrl,
                    ),
                    const SizedBox(height: 12),
                    _numField(
                      label: 'Latest Performance ($_unit) — Optional',
                      hint: hint,
                      ctrl: _latestCtrl,
                    ),
                    const SizedBox(height: 12),
                    _numField(
                      label: 'Target Performance ($_unit) — Optional',
                      hint: hint,
                      ctrl: _targetCtrl,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _expCtrl,
                      style: const TextStyle(color: AppColors.white),
                      decoration: InputDecoration(
                        labelText: 'Training Experience (Optional)',
                        hintText: 'e.g. 2 years',
                        hintStyle: const TextStyle(color: AppColors.hintWhite),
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

  Widget _numField({
    required String label,
    required String hint,
    required TextEditingController ctrl,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: AppColors.white),
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (trimmed.isEmpty) return null;
        final parsed = double.tryParse(trimmed);
        if (parsed == null || parsed <= 0) {
          return 'Enter a valid positive number in $_unit';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.hintWhite),
        labelStyle: const TextStyle(color: AppColors.mutedWhite),
        filled: true,
        fillColor: AppColors.inputFill,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
