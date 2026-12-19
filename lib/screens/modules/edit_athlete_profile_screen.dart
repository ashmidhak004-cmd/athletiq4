import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/athlete_onboarding_data.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';

class EditAthleteProfileScreen extends StatefulWidget {
  const EditAthleteProfileScreen({
    super.key,
    required this.initialData,
    this.authService,
    this.firestoreService,
  });

  final AthleteOnboardingData initialData;
  final AuthService? authService;
  final FirestoreService? firestoreService;

  @override
  State<EditAthleteProfileScreen> createState() =>
      _EditAthleteProfileScreenState();
}

class _EditAthleteProfileScreenState extends State<EditAthleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final AuthService _auth = widget.authService ?? AuthService();
  late final FirestoreService _firestore =
      widget.firestoreService ?? FirestoreService();

  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _phoneController;

  final List<String> _genders = const [
    'Male',
    'Female',
    'Other',
    'Prefer not to say',
  ];
  late String _selectedGender;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialData.fullName);
    _ageController = TextEditingController(
      text: widget.initialData.age != null ? '${widget.initialData.age}' : '',
    );
    _phoneController = TextEditingController(
      text: widget.initialData.phoneNumber,
    );
    _selectedGender =
        widget.initialData.gender != null &&
            _genders.contains(widget.initialData.gender)
        ? widget.initialData.gender!
        : 'Prefer not to say';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final user = _auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in again before editing your profile.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }
    if (user.uid != widget.initialData.uid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You can only edit your own athlete profile.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _firestore.updatePersonalAthleteProfile(
        uid: user.uid,
        fullName: _nameController.text.trim(),
        age: int.parse(_ageController.text.trim()),
        gender: _selectedGender,
        phoneNumber: _phoneController.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Athlete profile updated successfully.'),
          backgroundColor: AppColors.electricBlue,
        ),
      );
      Navigator.of(context).pop(true);
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to save athlete profile: ${error.message ?? error.code}',
          ),
          backgroundColor: AppColors.errorRed,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save athlete profile. Please try again.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = widget.initialData.email.trim().isNotEmpty
        ? widget.initialData.email.trim()
        : (_auth.currentUserEmail ?? 'Not available');

    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        title: const Text('Edit Athlete Profile'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                style: const TextStyle(color: AppColors.white),
                decoration: const InputDecoration(
                  labelText: 'Athlete Name',
                  filled: true,
                  fillColor: AppColors.cardNavy,
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 2) {
                    return 'Enter an athlete name with at least 2 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.next,
                style: const TextStyle(color: AppColors.white),
                decoration: const InputDecoration(
                  labelText: 'Age',
                  filled: true,
                  fillColor: AppColors.cardNavy,
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final age = int.tryParse(value?.trim() ?? '');
                  if (age == null || age < 1 || age > 120) {
                    return 'Enter a valid age from 1 to 120.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedGender,
                dropdownColor: AppColors.cardNavy,
                style: const TextStyle(color: AppColors.white),
                decoration: const InputDecoration(
                  labelText: 'Gender',
                  filled: true,
                  fillColor: AppColors.cardNavy,
                  border: OutlineInputBorder(),
                ),
                items: _genders
                    .map(
                      (gender) =>
                          DropdownMenuItem(value: gender, child: Text(gender)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _selectedGender = value);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+() -]')),
                ],
                textInputAction: TextInputAction.done,
                style: const TextStyle(color: AppColors.white),
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  filled: true,
                  fillColor: AppColors.cardNavy,
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final phone = value?.trim() ?? '';
                  if (phone.isEmpty) return null;
                  final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
                  if (digits.length < 7 || digits.length > 15) {
                    return 'Enter a valid phone number.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                initialValue: email,
                enabled: false,
                style: const TextStyle(color: AppColors.mutedWhite),
                decoration: const InputDecoration(
                  labelText: 'Email (read-only)',
                  filled: true,
                  fillColor: AppColors.inputFill,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.electricBlue,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size.fromHeight(50),
                ),
                child: Text(_isSaving ? 'Saving...' : 'Save Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
