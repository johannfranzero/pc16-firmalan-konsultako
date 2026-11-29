import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_repository.dart';
import '../data/sample_data.dart';
import '../models/appointment.dart';
import '../models/doctor.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/doctor_avatar.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/primary_button.dart';

/// What the booking screen needs: the doctor, plus the appointment to
/// change when the user is editing instead of booking.
class BookAppointmentArgs {
  final Doctor doctor;
  final Appointment? existing;

  const BookAppointmentArgs({required this.doctor, this.existing});
}

/// Booking form (R8). It does not save anything itself: on submit it
/// returns the filled-in [Appointment] to the previous screen with
/// Navigator.pop (R7), and that screen saves it.
class BookAppointmentScreen extends StatefulWidget {
  final BookAppointmentArgs args;

  const BookAppointmentScreen({super.key, required this.args});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController();
  final _reasonController = TextEditingController();

  DateTime? _date;
  String? _timeSlot;
  String? _gender;
  bool _isSaving = false;

  Doctor get _doctor => widget.args.doctor;
  Appointment? get _existing => widget.args.existing;
  bool get _isEditing => _existing != null;

  @override
  void initState() {
    super.initState();
    final existing = _existing;
    if (existing != null) {
      // Editing: start with the saved values.
      _nameController.text = existing.patientName;
      _ageController.text = '${existing.patientAge}';
      _phoneController.text = existing.contactNumber;
      _reasonController.text = existing.reason;
      _gender = existing.patientGender;
      _setDate(existing.dateTime);
      _timeSlot = Formatters.time(existing.dateTime);
    } else {
      // New booking: fill in what we know from the profile.
      final profile = AppRepository.instance.profile;
      _nameController.text = profile.fullName;
      _phoneController.text = profile.phone;
      final age = profile.age;
      if (age != null) _ageController.text = '$age';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _setDate(DateTime date) {
    _date = DateUtils.dateOnly(date);
    _dateController.text = Formatters.fullDate(date);
  }

  /// First day from today that the doctor holds clinic.
  DateTime _firstClinicDay() {
    var day = DateUtils.dateOnly(DateTime.now());
    while (!_doctor.isAvailableOn(day)) {
      day = day.add(const Duration(days: 1));
    }
    return day;
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? _firstClinicDay(),
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
      helpText: 'Clinic days: ${_doctor.scheduleLabel}',
      // Only the doctor's clinic days can be picked.
      selectableDayPredicate: _doctor.isAvailableOn,
    );
    if (picked != null) {
      setState(() => _setDate(picked));
    }
  }

  // ------------------------------------------------------------ validators

  String? _validateDate(String? value) {
    if (_date == null) return 'Please pick a date.';
    if (!_doctor.isAvailableOn(_date!)) {
      return 'Dr. ${_doctor.name} only holds clinic on ${_doctor.scheduleLabel}.';
    }
    return null;
  }

  String? _validateTimeSlot(String? slot) {
    if (slot == null) return 'Please choose a time slot.';
    final date = _date;
    if (date == null) return null; // the date field already shows an error
    final dateTime = SampleData.combine(date, slot);
    if (dateTime.isBefore(DateTime.now())) {
      return 'This time has already passed. Pick a later slot.';
    }
    final taken = AppRepository.instance.isSlotTaken(
      _doctor,
      dateTime,
      ignoreId: _existing?.id,
    );
    if (taken) return 'You already booked this time. Pick another slot.';
    return null;
  }

  // ------------------------------------------------------------ submit

  Future<void> _submit() async {
    // Runs every validator in the form; stops if any returns an error.
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fix the fields marked in red.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    // Simulated saving delay (R12).
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    final appointment = Appointment(
      id: _existing?.id ?? AppRepository.instance.newId('a'),
      doctor: _doctor,
      patientName: _nameController.text.trim(),
      patientAge: int.parse(_ageController.text.trim()),
      patientGender: _gender!,
      contactNumber: _phoneController.text.trim(),
      reason: _reasonController.text.trim(),
      dateTime: SampleData.combine(_date!, _timeSlot!),
    );
    // Send the result back to the screen that opened this one.
    Navigator.pop(context, appointment);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Appointment' : 'Book Appointment'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, AppSpacing.xl),
            children: [
              // ---------------------------------------------- doctor summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      DoctorAvatar(imagePath: _doctor.imagePath, size: 56),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _doctor.displayName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: colors.primary,
                              ),
                            ),
                            Text(
                              _doctor.specialty,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // ---------------------------------------------- schedule
              LabeledTextField(
                label: 'Date',
                controller: _dateController,
                hint: 'Choose a clinic day',
                readOnly: true,
                onTap: _pickDate,
                suffixIcon: Icons.calendar_month_rounded,
                validator: _validateDate,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Time slot', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              // FormField lets the chips take part in form validation.
              FormField<String>(
                initialValue: _timeSlot,
                validator: _validateTimeSlot,
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final slot in _doctor.timeSlots)
                          ChoiceChip(
                            label: Text(slot),
                            selected: field.value == slot,
                            onSelected: (_) {
                              setState(() => _timeSlot = slot);
                              field.didChange(slot);
                            },
                          ),
                      ],
                    ),
                    if (field.hasError) _ErrorText(field.errorText!),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // ---------------------------------------------- patient
              Text(
                'Patient details',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              LabeledTextField(
                label: 'Full name',
                controller: _nameController,
                hint: 'Juan Dela Cruz',
                validator: Validators.fullName,
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 96,
                    child: LabeledTextField(
                      label: 'Age',
                      controller: _ageController,
                      hint: '30',
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      validator: Validators.age,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Gender', style: theme.textTheme.titleSmall),
                        const SizedBox(height: AppSpacing.sm),
                        FormField<String>(
                          initialValue: _gender,
                          validator: (value) =>
                              value == null ? 'Please choose one.' : null,
                          builder: (field) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: [
                                  for (final gender in SampleData.genders)
                                    ChoiceChip(
                                      label: Text(gender),
                                      selected: field.value == gender,
                                      onSelected: (_) {
                                        setState(() => _gender = gender);
                                        field.didChange(gender);
                                      },
                                    ),
                                ],
                              ),
                              if (field.hasError) _ErrorText(field.errorText!),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              LabeledTextField(
                label: 'Contact number',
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
                label: 'Reason for the visit',
                controller: _reasonController,
                hint: 'Describe your symptoms or concern',
                maxLines: 4,
                maxLength: 200,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                validator: Validators.reason,
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: _isEditing ? 'Save Changes' : 'Book Appointment',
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

/// Red error line under a custom FormField, styled like TextFormField's.
class _ErrorText extends StatelessWidget {
  final String text;

  const _ErrorText(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm, left: AppSpacing.md),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}
