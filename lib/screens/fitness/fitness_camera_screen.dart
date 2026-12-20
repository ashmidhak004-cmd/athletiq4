import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../services/fitness_service.dart';
import '../../theme/app_colors.dart';
import 'fitness_knowledge_data.dart';
import 'fitness_result_screen.dart';

/// Live camera positioning verification, progress tracking, and verified
/// calculation screen for all 6 AthletiQ fitness assessments.
class FitnessCameraScreen extends StatefulWidget {
  const FitnessCameraScreen({
    super.key,
    required this.uid,
    required this.spec,
    this.exercise,
  });

  final String uid;
  final FitnessTestSpec spec;
  final StrengthExerciseSpec? exercise;

  @override
  State<FitnessCameraScreen> createState() => _FitnessCameraScreenState();
}

class _FitnessCameraScreenState extends State<FitnessCameraScreen>
    with WidgetsBindingObserver {
  final FitnessService _service = FitnessService();
  final _formKey = GlobalKey<FormState>();

  CameraController? _cameraController;
  bool _isInitializingCamera = false;
  bool _cameraReady = false;
  bool _insecureContext = false;
  bool _cameraUnavailable = false;
  bool _permissionDenied = false;
  bool _permissionPermanentlyDenied = false;
  bool _awaitingSettingsReturn = false;
  String? _cameraNotice;

  // Live AI positioning verification state
  bool _checkingFrame = false;
  bool _positioningPassed = false;
  bool _manualOverrideEnabled = false;
  String _detectorStatus = 'Waiting for camera check';
  List<String> _guidance = const [
    'Tap "Check Positioning" to verify lighting, visibility, and starting posture.',
  ];
  Map<String, bool> _visibilityChecks = const {};
  Map<String, dynamic> _detectedAngles = const {};

  // Active assessment state
  bool _assessmentStarted = false;
  bool _isAnalyzing = false;
  Timer? _countdownTimer;
  int _remainingSeconds = 30;
  int _wallTossCount = 0;

  // Real calibrated / verified test inputs (never hardcoded dummy values)
  final _inputA = TextEditingController();
  final _inputB = TextEditingController();
  final _inputC = TextEditingController();
  final _inputD = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    _cameraController?.dispose();
    _inputA.dispose();
    _inputB.dispose();
    _inputC.dispose();
    _inputD.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_cameraReady || _isInitializingCamera) return;
    if (_awaitingSettingsReturn ||
        _permissionDenied ||
        _insecureContext ||
        _cameraUnavailable) {
      _awaitingSettingsReturn = false;
      _initCamera();
    }
  }

  bool _isSecureWebContext() {
    if (!kIsWeb) return true;
    final scheme = Uri.base.scheme.toLowerCase();
    final host = Uri.base.host.toLowerCase();
    return scheme == 'https' ||
        host == 'localhost' ||
        host == '127.0.0.1' ||
        host == '[::1]';
  }

  String _currentOriginLabel() {
    final base = Uri.base;
    if (base.host.isEmpty) return base.scheme;
    final portPart = base.hasPort ? ':${base.port}' : '';
    return '${base.scheme}://${base.host}$portPart';
  }

  Future<void> _openSettings() async {
    if (kIsWeb) return;
    _awaitingSettingsReturn = true;
    final opened = await openAppSettings();
    if (!opened && mounted) {
      _awaitingSettingsReturn = false;
      setState(() {
        _cameraNotice =
            'Could not open device settings automatically. Open Settings manually, allow Camera access for AthletiQ, then tap Retry Camera Permission.';
      });
    }
  }

  void _handleCameraError(String? code, String? description) {
    final normalizedCode = (code ?? '').toLowerCase();
    final normalizedDesc = (description ?? '').toLowerCase();

    final isSecurityIssue = normalizedCode == 'securityerror' ||
        normalizedDesc.contains('secure context') ||
        normalizedDesc.contains('only secure origins') ||
        normalizedDesc.contains('mediadevices') ||
        (kIsWeb && !_isSecureWebContext());

    if (isSecurityIssue) {
      setState(() {
        _insecureContext = true;
        _cameraUnavailable = false;
        _permissionDenied = false;
        _permissionPermanentlyDenied = false;
        _cameraNotice =
            'Live camera access is blocked because this page is loaded over an insecure connection (${_currentOriginLabel()}). This is not a camera permission error.';
      });
      return;
    }

    final isPermanentlyBlocked =
        normalizedCode == 'cameraaccessdeniedwithoutprompt' ||
            normalizedCode == 'cameraaccessrestricted' ||
            normalizedCode == 'permissiondenied';

    final isDenied = isPermanentlyBlocked ||
        normalizedCode == 'cameraaccessdenied' ||
        normalizedCode == 'notallowederror' ||
        normalizedDesc.contains('permission denied') ||
        normalizedDesc.contains('not allowed');

    if (isDenied) {
      setState(() {
        _permissionDenied = true;
        _permissionPermanentlyDenied = isPermanentlyBlocked;
        _cameraNotice = kIsWeb
            ? 'Camera access is blocked in your browser. Enable Camera permission for this site, then tap Retry Camera Permission.'
            : isPermanentlyBlocked
                ? 'Camera permission is disabled for AthletiQ. Open app settings to allow camera access, then return to AthletiQ.'
                : 'Camera permission is required for live positioning verification. Tap Retry Camera Permission to allow access.';
      });
      return;
    }

    final isNotFound = normalizedCode == 'cameranotfound' ||
        normalizedCode == 'notfounderror';
    final isInUse = normalizedCode == 'notreadableerror' ||
        normalizedCode == 'trackstarterror';

    setState(() {
      _cameraUnavailable = true;
      if (isNotFound) {
        _cameraNotice =
            'No camera was detected on this device. Connect or enable a camera, then tap Retry Camera.';
      } else if (isInUse) {
        _cameraNotice =
            'The camera is currently in use by another app or browser tab. Close it and tap Retry Camera.';
      } else {
        _cameraNotice =
            'Camera could not be started${code != null && code.isNotEmpty ? ' ($code)' : ''}. You can retry below or record supervised measurements.';
      }
    });
  }

  Future<void> _initCamera() async {
    if (_isInitializingCamera) return;

    final previousController = _cameraController;
    _cameraController = null;

    setState(() {
      _isInitializingCamera = true;
      _cameraReady = false;
      _insecureContext = false;
      _cameraUnavailable = false;
      _permissionDenied = false;
      _permissionPermanentlyDenied = false;
      _cameraNotice = null;
    });

    if (previousController != null) {
      try {
        await previousController.dispose();
      } catch (error) {
        debugPrint('Previous camera dispose failed: $error');
      }
    }
    if (!mounted) return;

    try {
      if (kIsWeb) {
        // Check secure context before calling getUserMedia so plain HTTP never
        // triggers a misleading camera-permission error.
        if (!_isSecureWebContext()) {
          setState(() {
            _insecureContext = true;
            _cameraNotice =
                'Live camera access is blocked because this page is loaded over an insecure connection (${_currentOriginLabel()}). This is not a camera permission error.';
          });
          return;
        }
      } else {
        final status = await Permission.camera.request();
        if (!mounted) return;
        if (status.isPermanentlyDenied || status.isRestricted) {
          setState(() {
            _permissionDenied = true;
            _permissionPermanentlyDenied = true;
            _cameraNotice =
                'Camera permission is disabled for AthletiQ. Open app settings to enable it, then return to AthletiQ or tap Retry Camera Permission.';
          });
          return;
        }
        if (!status.isGranted) {
          setState(() {
            _permissionDenied = true;
            _cameraNotice =
                'Camera permission is required for live positioning verification. Tap Retry Camera Permission to allow access.';
          });
          return;
        }
      }

      // On Web, availableCameras() and controller.initialize() trigger the
      // browser's native getUserMedia permission prompt directly (compatible
      // with iPhone Safari and Android browsers).
      final cameras = await availableCameras();
      if (!mounted) return;
      if (cameras.isEmpty) {
        setState(() {
          _cameraUnavailable = true;
          _cameraNotice =
              'No camera detected on this device. You can retry below or still record supervised measurements.';
        });
        return;
      }

      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _cameraReady = true;
      });
    } on CameraException catch (error) {
      debugPrint('CameraException (${error.code}): ${error.description}');
      if (mounted) {
        _handleCameraError(error.code, error.description);
      }
    } catch (error) {
      debugPrint('Camera initialization failed: $error');
      if (mounted) {
        _handleCameraError(null, error.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _isInitializingCamera = false;
        });
      }
    }
  }

  Future<void> _checkPositioning() async {
    if (_checkingFrame) return;
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) {
      setState(() {
        _detectorStatus = 'Camera unavailable';
        _guidance = const [
          'Start the camera or proceed with supervised measurement mode below.',
        ];
      });
      return;
    }

    setState(() {
      _checkingFrame = true;
      _detectorStatus = 'Analyzing frame...';
    });

    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);

      final result = await _service.verifyFrame(
        testId: widget.spec.id,
        exerciseId: widget.exercise?.id,
        imageBase64: base64Image,
      );

      if (!mounted) return;
      final passed = result['positioning_passed'] == true;
      final rawGuidance = result['guidance'];
      final rawVis = result['visibility_checks'];
      final rawAngles = result['angles'];

      setState(() {
        _checkingFrame = false;
        _positioningPassed = passed;
        _detectorStatus = (result['detector'] as String?) ?? 'opencv';
        _guidance = rawGuidance is Iterable
            ? rawGuidance.map((e) => e.toString()).toList()
            : const ['Adjust positioning and retry.'];
        _visibilityChecks = rawVis is Map
            ? rawVis.map((k, v) => MapEntry(k.toString(), v == true))
            : const {};
        _detectedAngles = rawAngles is Map
            ? Map<String, dynamic>.from(rawAngles)
            : const {};
      });
    } catch (error) {
      debugPrint('Frame verification error: $error');
      if (!mounted) return;
      setState(() {
        _checkingFrame = false;
        _positioningPassed = false;
        _detectorStatus = 'Backend unreachable';
        _guidance = const [
          'Could not reach the FastAPI vision server (check backend & API_BASE_URL). '
              'Ensure the athlete position matches instructions, then enable supervised mode to continue.',
        ];
      });
    }
  }

  void _startAssessment() {
    setState(() {
      _assessmentStarted = true;
    });
    if (widget.spec.id == 'wall_toss') {
      _startWallTossTimer();
    }
  }

  void _startWallTossTimer() {
    _countdownTimer?.cancel();
    setState(() {
      _remainingSeconds = 30;
      _wallTossCount = 0;
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() => _remainingSeconds = 0);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  Future<void> _submitAndAnalyze() async {
    if (_isAnalyzing) return;
    if (widget.spec.id != 'wall_toss' &&
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isAnalyzing = true);

    try {
      double resultValue;
      String unit = widget.spec.unit;
      bool calibrated = true;
      String source = _positioningPassed
          ? 'Camera Verified'
          : 'Supervised Measurement';
      Map<String, dynamic> metrics = {};
      List<String> feedback = [];

      switch (widget.spec.id) {
        case 'vertical_jump':
          final standing = double.parse(_inputA.text.trim());
          final peak = double.parse(_inputB.text.trim());
          if (peak < standing) {
            throw const FormatException(
              'Peak jump reach must be greater than or equal to standing reach.',
            );
          }
          resultValue = double.parse((peak - standing).toStringAsFixed(1));
          unit = 'cm';
          metrics = {
            'standing_reach_cm': standing,
            'peak_reach_cm': peak,
          };
          feedback = [
            'Recorded vertical jump height: ${resultValue.toStringAsFixed(1)} cm.',
            'Retest with identical footwear, surface, and warm-up (NSCA 3rd Ed., p. 253).',
          ];

        case 'one_rm':
          final weight = double.parse(_inputA.text.trim());
          final reps = int.parse(_inputB.text.trim());
          if (reps < 1 || reps > 30) {
            throw const FormatException('Repetitions must be between 1 and 30.');
          }
          try {
            final apiRes = await _service.calculate1RMRemote(
              exerciseId: widget.exercise!.id,
              weightKg: weight,
              reps: reps,
            );
            resultValue = (apiRes['estimated_1rm_kg'] as num).toDouble();
            feedback = ((apiRes['feedback'] as Iterable?) ?? const [])
                .map((e) => e.toString())
                .toList();
            source = _positioningPassed
                ? 'AI Posture + Epley'
                : 'Epley Formula';
          } catch (_) {
            resultValue = FitnessService.calculateEpley1RMLocal(weight, reps);
            feedback = [
              'Estimated 1RM for ${widget.exercise!.name}: ${resultValue.toStringAsFixed(1)} kg (Epley).',
              if (reps > 10)
                'Epley estimates are most accurate at 10 repetitions or fewer.',
            ];
            source = 'Epley Formula (Local)';
          }
          unit = 'kg';
          metrics = {
            'exercise': widget.exercise!.name,
            'muscle_group': widget.exercise!.muscleGroup,
            'weight_kg': weight,
            'reps': reps,
            'formula': 'Epley: W × (1 + R / 30)',
          };

        case 'sit_and_reach':
          final reachCm = double.parse(_inputA.text.trim());
          resultValue = double.parse(reachCm.toStringAsFixed(1));
          unit = 'cm';
          metrics = {
            'reach_cm': resultValue,
            'heel_reference_cm': 38.0,
          };
          feedback = [
            'Recorded sit-and-reach score: ${resultValue.toStringAsFixed(1)} cm.',
            resultValue < 38.0
                ? 'Below the 38 cm (15 in) heel-line reference (NSCA 3rd Ed., p. 267).'
                : 'At or beyond the 38 cm (15 in) heel-line reference (NSCA 3rd Ed., p. 267).',
          ];

        case 'ruler_drop':
          final dropCm = double.parse(_inputA.text.trim());
          if (dropCm <= 0 || dropCm > 100) {
            throw const FormatException(
              'Drop distance must be between 0 and 100 cm.',
            );
          }
          try {
            final apiRes = await _service.analyzeSessionRemote({
              'test_id': 'ruler_drop',
              'drop_distance_cm': dropCm,
            });
            resultValue = (apiRes['result_value'] as num).toDouble();
            feedback = ((apiRes['feedback'] as Iterable?) ?? const [])
                .map((e) => e.toString())
                .toList();
          } catch (_) {
            const g = 9.80665;
            resultValue = double.parse(
              (math.sqrt((2.0 * (dropCm / 100.0)) / g) * 1000.0)
                  .toStringAsFixed(1),
            );
            feedback = [
              'Estimated reaction time: ${resultValue.toStringAsFixed(1)} ms (t = √(2d / g)).',
              'Repeat 3–5 randomized drops for reliable assessment.',
            ];
          }
          unit = 'ms';
          metrics = {'drop_distance_cm': dropCm, 'formula': 'sqrt(2d / g)'};

        case 'y_balance':
          final ant = double.parse(_inputA.text.trim());
          final pm = double.parse(_inputB.text.trim());
          final pl = double.parse(_inputC.text.trim());
          final ll = double.parse(_inputD.text.trim());
          if (ll <= 0) {
            throw const FormatException(
              'Limb length must be greater than 0 cm.',
            );
          }
          resultValue = double.parse(
            (((ant + pm + pl) / (3.0 * ll)) * 100.0).toStringAsFixed(1),
          );
          unit = '% LL';
          metrics = {
            'anterior_cm': ant,
            'posteromedial_cm': pm,
            'posterolateral_cm': pl,
            'limb_length_cm': ll,
          };
          feedback = [
            'Y-Balance composite score: ${resultValue.toStringAsFixed(1)}% LL.',
            'Test both legs to compare dynamic single-leg symmetry.',
          ];

        case 'wall_toss':
          resultValue = _wallTossCount.toDouble();
          unit = 'catches';
          metrics = {
            'duration_seconds': 30,
            'alternating_catches': _wallTossCount,
          };
          feedback = [
            'Recorded $_wallTossCount alternating catches in 30 seconds.',
            'Use the same 2 m line and ball type for progress tracking.',
          ];

        default:
          throw const FormatException('Unsupported test type.');
      }

      if (!mounted) return;
      setState(() => _isAnalyzing = false);
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => FitnessResultScreen(
            uid: widget.uid,
            spec: widget.spec,
            exercise: widget.exercise,
            resultValue: resultValue,
            unit: unit,
            calibrated: calibrated,
            assessmentSource: source,
            feedback: feedback,
            secondaryMetrics: metrics,
          ),
        ),
      );
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() => _isAnalyzing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isAnalyzing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not calculate result: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canStart = _positioningPassed || _manualOverrideEnabled;

    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: Text(
          widget.exercise != null
              ? widget.exercise!.name
              : widget.spec.shortName,
        ),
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
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildCameraPanel(),
              const SizedBox(height: 14),
              _buildPositioningPanel(),
              const SizedBox(height: 14),
              if (!_assessmentStarted) ...[
                if (!canStart)
                  CheckboxListTile(
                    value: _manualOverrideEnabled,
                    onChanged: (v) =>
                        setState(() => _manualOverrideEnabled = v ?? false),
                    activeColor: AppColors.electricBlue,
                    tileColor: AppColors.cardNavy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppColors.inputBorder),
                    ),
                    title: const Text(
                      'Supervised / Manual Positioning Confirmed',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text(
                      'Check only if a coach/partner verified positioning or the AI server is offline.',
                      style: TextStyle(
                        color: AppColors.mutedWhite,
                        fontSize: 12,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: canStart ? _startAssessment : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.electricBlue,
                      disabledBackgroundColor:
                          AppColors.inputBorder.withValues(alpha: 0.5),
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text(
                      'Begin Assessment',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ] else ...[
                _buildMeasurementForm(),
                const SizedBox(height: 14),
                SizedBox(
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _isAnalyzing ? null : _submitAndAnalyze,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.electricBlue,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: _isAnalyzing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : const Icon(Icons.analytics_rounded),
                    label: Text(
                      _isAnalyzing ? 'Calculating...' : 'Calculate & View Summary',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraPanel() {
    if (_isInitializingCamera) {
      return Container(
        constraints: const BoxConstraints(minHeight: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardNavy,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.inputBorder),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: AppColors.electricBlueBright,
              ),
              SizedBox(height: 12),
              Text(
                'Starting camera...',
                style: TextStyle(color: AppColors.mutedWhite, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    if (_insecureContext) {
      return Container(
        constraints: const BoxConstraints(minHeight: 220),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardNavy,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.6)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              color: Colors.amberAccent,
              size: 40,
            ),
            const SizedBox(height: 10),
            const Text(
              'HTTPS Connection Required',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _cameraNotice ??
                  'Live camera access requires a secure HTTPS connection.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.mutedWhite,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: const Text(
                'iPhone Safari and Android browsers block the camera on plain http:// addresses. Open AthletiQ via https:// (or localhost on the same device) to enable live camera verification.',
                style: TextStyle(
                  color: AppColors.mutedWhite,
                  fontSize: 12.5,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: _initCamera,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricBlue,
                foregroundColor: AppColors.white,
              ),
              label: const Text('Retry Camera'),
            ),
          ],
        ),
      );
    }

    if (_permissionDenied) {
      return Container(
        constraints: const BoxConstraints(minHeight: 220),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardNavy,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.inputBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.no_photography_outlined,
              color: AppColors.electricBlueBright,
              size: 40,
            ),
            const SizedBox(height: 10),
            Text(
              _permissionPermanentlyDenied
                  ? 'Camera Access Blocked'
                  : 'Camera Permission Needed',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _cameraNotice ?? 'Camera permission required.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.mutedWhite,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            if (kIsWeb) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How to enable camera on iPhone Safari:',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      '1. Tap the page menu / "aA" icon in Safari\'s address bar → Website Settings → Camera → Allow.\n'
                      '2. Or open iPhone Settings → Apps → Safari → Camera → Allow.\n'
                      '3. Return to AthletiQ and tap Retry Camera Permission below.',
                      style: TextStyle(
                        color: AppColors.mutedWhite,
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Android browser: tap the lock/settings icon in the address bar → Permissions / Site settings → Camera → Allow.',
                      style: TextStyle(
                        color: AppColors.mutedWhite,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: _initCamera,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.electricBlue,
                  foregroundColor: AppColors.white,
                ),
                label: const Text('Retry Camera Permission'),
              ),
            ] else ...[
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  if (_permissionPermanentlyDenied)
                    ElevatedButton.icon(
                      onPressed: _openSettings,
                      icon: const Icon(Icons.settings_outlined, size: 18),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.electricBlue,
                        foregroundColor: AppColors.white,
                      ),
                      label: const Text('Open Settings'),
                    ),
                  _permissionPermanentlyDenied
                      ? OutlinedButton.icon(
                          onPressed: _initCamera,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.electricBlueBright,
                            side: const BorderSide(
                              color: AppColors.electricBlueBright,
                            ),
                          ),
                          label: const Text('Retry Camera Permission'),
                        )
                      : ElevatedButton.icon(
                          onPressed: _initCamera,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.electricBlue,
                            foregroundColor: AppColors.white,
                          ),
                          label: const Text('Retry Camera Permission'),
                        ),
                ],
              ),
            ],
          ],
        ),
      );
    }

    if (_cameraUnavailable || !_cameraReady || _cameraController == null) {
      return Container(
        constraints: const BoxConstraints(minHeight: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardNavy,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.inputBorder),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.videocam_off_outlined,
                color: AppColors.electricBlueBright,
                size: 38,
              ),
              const SizedBox(height: 10),
              Text(
                _cameraNotice ??
                    'Camera could not be started on this device. You can still record verified measurements below.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.mutedWhite,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: _initCamera,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.electricBlue,
                  foregroundColor: AppColors.white,
                ),
                label: const Text('Retry Camera'),
              ),
            ],
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          AspectRatio(
            aspectRatio: 3 / 4,
            child: CameraPreview(_cameraController!),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: Colors.black.withValues(alpha: 0.55),
            child: Row(
              children: [
                Icon(
                  _positioningPassed
                      ? Icons.check_circle_rounded
                      : Icons.center_focus_strong_rounded,
                  color: _positioningPassed
                      ? Colors.greenAccent
                      : AppColors.electricBlueBright,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _positioningPassed
                        ? 'Starting position verified'
                        : _detectorStatus,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _checkingFrame ? null : _checkPositioning,
                  child: Text(
                    _checkingFrame ? 'Checking...' : 'Check Positioning',
                    style: const TextStyle(
                      color: AppColors.electricBlueBright,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPositioningPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardNavy,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _positioningPassed
              ? Colors.greenAccent.withValues(alpha: 0.6)
              : AppColors.inputBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Positioning Guidance',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ..._guidance.map(
            (g) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• $g',
                style: const TextStyle(
                  color: AppColors.mutedWhite,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
          ),
          if (_visibilityChecks.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _visibilityChecks.entries
                  .map(
                    (e) => Chip(
                      label: Text(
                        '${e.key}: ${e.value ? 'OK' : 'Hidden'}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      backgroundColor: e.value
                          ? AppColors.electricBlue.withValues(alpha: 0.25)
                          : AppColors.inputFill,
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
          ],
          if (_detectedAngles.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Joint Angles: ${_detectedAngles.entries.map((e) => '${e.key} ${e.value}°').join(' • ')}',
              style: const TextStyle(
                color: AppColors.electricBlueBright,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMeasurementForm() {
    if (widget.spec.id == 'wall_toss') {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardNavy,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.electricBlue),
        ),
        child: Column(
          children: [
            Text(
              'Time Remaining: $_remainingSeconds s',
              style: const TextStyle(
                color: AppColors.electricBlueBright,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$_wallTossCount',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 52,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Text(
              'Alternating Catches',
              style: TextStyle(color: AppColors.mutedWhite),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: _wallTossCount > 0
                      ? () => setState(() => _wallTossCount--)
                      : null,
                  icon: const Icon(Icons.remove_rounded),
                  label: const Text('Undo'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => setState(() => _wallTossCount++),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.electricBlue,
                    foregroundColor: AppColors.white,
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Count Catch'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _startWallTossTimer,
              child: const Text('Restart 30s Timer'),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardNavy,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Verified Measurements / Inputs',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ...switch (widget.spec.id) {
              'vertical_jump' => [
                _numInput(_inputA, 'Standing Reach (cm)', 'e.g. 220'),
                const SizedBox(height: 12),
                _numInput(_inputB, 'Peak Jump Reach (cm)', 'e.g. 274'),
              ],
              'one_rm' => [
                _numInput(_inputA, 'Weight Lifted (kg)', 'e.g. 60'),
                const SizedBox(height: 12),
                _numInput(
                  _inputB,
                  'Clean Repetitions (1–30)',
                  'e.g. 5',
                  isInteger: true,
                ),
              ],
              'sit_and_reach' => [
                _numInput(
                  _inputA,
                  'Reach Reading (cm, 38 cm = heel line)',
                  'e.g. 42',
                ),
              ],
              'ruler_drop' => [
                _numInput(_inputA, 'Ruler Catch Distance (cm)', 'e.g. 16.5'),
              ],
              'y_balance' => [
                _numInput(_inputA, 'Anterior Reach (cm)', 'e.g. 64'),
                const SizedBox(height: 10),
                _numInput(_inputB, 'Posteromedial Reach (cm)', 'e.g. 92'),
                const SizedBox(height: 10),
                _numInput(_inputC, 'Posterolateral Reach (cm)', 'e.g. 88'),
                const SizedBox(height: 10),
                _numInput(_inputD, 'Stance Limb Length (cm)', 'e.g. 90'),
              ],
              _ => const <Widget>[],
            },
          ],
        ),
      ),
    );
  }

  Widget _numInput(
    TextEditingController controller,
    String label,
    String hint, {
    bool isInteger = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: !isInteger),
      style: const TextStyle(color: AppColors.white),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (text.isEmpty) return 'Required';
        if (isInteger) {
          final parsed = int.tryParse(text);
          if (parsed == null || parsed <= 0) return 'Enter a valid whole number';
        } else {
          final parsed = double.tryParse(text);
          if (parsed == null || parsed < 0) return 'Enter a valid number';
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
