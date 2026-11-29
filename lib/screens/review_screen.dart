import 'package:flutter/material.dart';

import '../models/appointment.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/doctor_avatar.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/rating_stars.dart';

/// What the Review screen sends back to the Appointments screen.
class ReviewResult {
  final int stars;
  final String comment;

  const ReviewResult({required this.stars, required this.comment});
}

/// Lets the patient rate a completed visit.
class ReviewScreen extends StatefulWidget {
  final Appointment appointment;

  const ReviewScreen({super.key, required this.appointment});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _commentController = TextEditingController(
    text: widget.appointment.reviewComment ?? '',
  );
  late int _stars = widget.appointment.rating ?? 0;
  bool _isSaving = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    Navigator.pop(
      context,
      ReviewResult(stars: _stars, comment: _commentController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appointment = widget.appointment;
    final doctor = appointment.doctor;

    return Scaffold(
      appBar: AppBar(title: const Text('Review')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              20,
              AppSpacing.md,
              20,
              AppSpacing.xl,
            ),
            children: [
              Center(
                child: DoctorAvatar(imagePath: doctor.imagePath, size: 120),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                doctor.displayName,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.primary,
                ),
              ),
              Text(
                '${doctor.specialty} • visited ${Formatters.shortDate(appointment.dateTime)}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'How was your visit?',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              FormField<int>(
                autovalidateMode: AutovalidateMode.onUserInteraction,
                initialValue: _stars,
                validator: (value) => (value ?? 0) == 0
                    ? 'Please tap a star to rate the visit.'
                    : null,
                builder: (field) => Column(
                  children: [
                    RatingStars(
                      rating: field.value ?? 0,
                      size: 36,
                      onChanged: (stars) {
                        setState(() => _stars = stars);
                        field.didChange(stars);
                      },
                    ),
                    if (field.hasError)
                      Text(
                        field.errorText!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.error,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              LabeledTextField(
                label: 'Comment',
                controller: _commentController,
                hint: 'Tell other residents about your visit',
                maxLines: 5,
                maxLength: 300,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                validator: (value) {
                  final empty = Validators.required(value, 'comment');
                  if (empty != null) return empty;
                  if (value!.trim().length < 10) {
                    return 'Please write at least 10 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: 'Submit Review',
                isLoading: _isSaving,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
