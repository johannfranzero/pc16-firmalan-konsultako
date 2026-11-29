import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/appointment.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/primary_button.dart';

/// Asks why the user is cancelling, then returns the reason (a String)
/// to the previous screen. Backing out returns nothing.
class CancelAppointmentScreen extends StatefulWidget {
  final Appointment appointment;

  const CancelAppointmentScreen({super.key, required this.appointment});

  @override
  State<CancelAppointmentScreen> createState() =>
      _CancelAppointmentScreenState();
}

class _CancelAppointmentScreenState extends State<CancelAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otherController = TextEditingController();
  String? _reason;

  bool get _isOther => _reason == 'Other';

  @override
  void dispose() {
    _otherController.dispose();
    super.dispose();
  }

  String? _validateOther(String? value) {
    if (!_isOther) return null;
    if (value == null || value.trim().length < 5) {
      return 'Please tell us the reason (at least 5 characters).';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final reason = _isOther ? _otherController.text.trim() : _reason!;
    Navigator.pop(context, reason);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appointment = widget.appointment;

    return Scaffold(
      appBar: AppBar(title: const Text('Cancel Appointment')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, AppSpacing.xl),
            children: [
              Text(
                'You are cancelling your visit with ${appointment.doctor.displayName} '
                'on ${Formatters.fullDate(appointment.dateTime)} at '
                '${Formatters.time(appointment.dateTime)}. Telling us why helps the '
                'health center give the slot to another resident.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              FormField<String>(
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) =>
                    value == null ? 'Please choose a reason.' : null,
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final reason in SampleData.cancelReasons)
                      _ReasonTile(
                        text: reason,
                        selected: field.value == reason,
                        onTap: () {
                          setState(() => _reason = reason);
                          field.didChange(reason);
                        },
                      ),
                    if (field.hasError)
                      Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.md),
                        child: Text(
                          field.errorText!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // AnimatedSize smoothly opens the text box for "Other".
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                child: _isOther
                    ? Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.lg),
                        child: LabeledTextField(
                          label: 'Your reason',
                          controller: _otherController,
                          hint: 'Type your reason here',
                          maxLines: 3,
                          validator: _validateOther,
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(label: 'Cancel Appointment', onPressed: _submit),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Keep my appointment'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A radio-style choice row.
class _ReasonTile extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;

  const _ReasonTile({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: ListTile(
        onTap: onTap,
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_unchecked_rounded,
          color: colors.primary,
        ),
        title: Text(text),
      ),
    );
  }
}
