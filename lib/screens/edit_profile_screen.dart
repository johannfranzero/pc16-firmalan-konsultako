import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/primary_button.dart';

/// Edits the profile. Receives the current [UserProfile] and returns the
/// updated one to the Profile screen with Navigator.pop (R7).
class EditProfileScreen extends StatefulWidget {
  final UserProfile profile;

  const EditProfileScreen({super.key, required this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.profile.fullName,
  );
  late final _phoneController = TextEditingController(
    text: widget.profile.phone,
  );
  late final _emailController = TextEditingController(
    text: widget.profile.email,
  );
  late final _barangayController = TextEditingController(
    text: widget.profile.barangay,
  );
  final _birthController = TextEditingController();
  DateTime? _birthDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final birth = widget.profile.birthDate;
    if (birth != null) _setBirthDate(birth);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _barangayController.dispose();
    _birthController.dispose();
    super.dispose();
  }

  void _setBirthDate(DateTime date) {
    _birthDate = date;
    _birthController.text = Formatters.shortDate(date);
  }

  Future<void> _pickBirthDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(today.year - 25),
      firstDate: DateTime(today.year - 120),
      lastDate: today,
      helpText: 'Date of birth',
      initialEntryMode: DatePickerEntryMode.input,
    );
    if (picked != null) setState(() => _setBirthDate(picked));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    final updated = widget.profile.copyWith(
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      barangay: _barangayController.text.trim(),
      birthDate: _birthDate,
    );
    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, AppSpacing.xl),
            children: [
              Text(
                'Your details pre-fill every booking, so keep them up to date.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              LabeledTextField(
                label: 'Full name',
                controller: _nameController,
                validator: Validators.fullName,
              ),
              const SizedBox(height: AppSpacing.lg),
              LabeledTextField(
                label: 'Phone number',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
                validator: Validators.phone,
              ),
              const SizedBox(height: AppSpacing.lg),
              LabeledTextField(
                label: 'Email',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: AppSpacing.lg),
              LabeledTextField(
                label: 'Barangay',
                controller: _barangayController,
                validator: (v) => Validators.required(v, 'barangay'),
              ),
              const SizedBox(height: AppSpacing.lg),
              LabeledTextField(
                label: 'Date of birth',
                controller: _birthController,
                hint: 'DD / MM / YYYY',
                readOnly: true,
                onTap: _pickBirthDate,
                suffixIcon: Icons.cake_outlined,
                validator: (_) => _birthDate == null
                    ? 'Please enter your date of birth.'
                    : null,
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: 'Update Profile',
                isLoading: _isSaving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
