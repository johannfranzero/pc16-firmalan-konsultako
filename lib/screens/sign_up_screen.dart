import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_repository.dart';
import '../models/user_profile.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/primary_button.dart';

/// Simulated sign up: creates the one local account on this phone.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _barangayController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    for (final c in [
      _nameController,
      _emailController,
      _phoneController,
      _barangayController,
      _passwordController,
      _confirmController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validateConfirm(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please type your password again.';
    }
    if (value != _passwordController.text) return 'Passwords do not match.';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final profile = UserProfile(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      barangay: _barangayController.text.trim(),
    );
    await AppRepository.instance.signUp(profile, _passwordController.text);
    if (!mounted) return;

    // Clear the login and sign-up pages from the back stack.
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.main,
      (route) => false,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Welcome to KonsultaKo, ${profile.firstName}!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('New Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screen,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your account is saved on this phone only.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                LabeledTextField(
                  label: 'Full name',
                  controller: _nameController,
                  hint: 'Juan Dela Cruz',
                  validator: Validators.fullName,
                ),
                const SizedBox(height: AppSpacing.lg),
                LabeledTextField(
                  label: 'Email',
                  controller: _emailController,
                  hint: 'example@example.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: AppSpacing.lg),
                LabeledTextField(
                  label: 'Mobile number',
                  controller: _phoneController,
                  hint: '09XXXXXXXXX',
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11),
                  ],
                  validator: Validators.phone,
                ),
                const SizedBox(height: AppSpacing.lg),
                LabeledTextField(
                  label: 'Barangay',
                  controller: _barangayController,
                  hint: 'Brgy. San Isidro',
                  validator: (v) => Validators.required(v, 'barangay'),
                ),
                const SizedBox(height: AppSpacing.lg),
                LabeledTextField(
                  label: 'Password',
                  controller: _passwordController,
                  hint: 'At least 8 characters',
                  isPassword: true,
                  validator: Validators.newPassword,
                ),
                const SizedBox(height: AppSpacing.lg),
                LabeledTextField(
                  label: 'Confirm password',
                  controller: _confirmController,
                  hint: 'Type it again',
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: _validateConfirm,
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: 'Sign Up',
                  isLoading: _isLoading,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Already have an account? Log in'),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
