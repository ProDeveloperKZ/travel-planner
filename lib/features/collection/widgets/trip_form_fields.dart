import 'package:flutter/material.dart';

import '../trip.dart';

class TripFormFields extends StatelessWidget {
  const TripFormFields({
    super.key,
    required this.titleController,
    required this.countryController,
    required this.codeController,
    required this.startController,
    required this.endController,
    required this.budgetController,
    required this.ratingController,
    required this.notesController,
    required this.status,
    required this.onStatusChanged,
    required this.onPickStartDate,
    required this.onPickEndDate,
    required this.startDate,
    required this.endDate,
  });

  final TextEditingController titleController;
  final TextEditingController countryController;
  final TextEditingController codeController;
  final TextEditingController startController;
  final TextEditingController endController;
  final TextEditingController budgetController;
  final TextEditingController ratingController;
  final TextEditingController notesController;
  final TripStatus status;
  final ValueChanged<TripStatus> onStatusChanged;
  final VoidCallback onPickStartDate;
  final VoidCallback onPickEndDate;
  final DateTime? startDate;
  final DateTime? endDate;

  static String? validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? validateBudget(String? value) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) return 'Enter a positive budget';
    return null;
  }

  static String? validateRating(String? value) {
    final parsed = int.tryParse((value ?? '').trim());
    if (parsed == null || parsed < 1 || parsed > 5) return 'Rating 1 to 5';
    return null;
  }

  static String? validateEndDate(DateTime? start, DateTime? end) {
    if (end == null) return 'End date is required';
    if (start != null && end.isBefore(start)) {
      return 'End date must be on or after start date';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          key: const ValueKey('trip-title-field'),
          controller: titleController,
          textInputAction: TextInputAction.next,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          decoration: const InputDecoration(
            labelText: 'Trip title',
            border: OutlineInputBorder(),
          ),
          validator: (v) => validateRequired(v, 'Title'),
        ),
        const SizedBox(height: 12),
        _CountryPairRow(
          countryController: countryController,
          codeController: codeController,
        ),
        const SizedBox(height: 12),
        _DatePairRow(
          startController: startController,
          endController: endController,
          onPickStartDate: onPickStartDate,
          onPickEndDate: onPickEndDate,
          startDate: startDate,
          endDate: endDate,
        ),
        const SizedBox(height: 12),
        _BudgetRatingRow(
          budgetController: budgetController,
          ratingController: ratingController,
        ),
        const SizedBox(height: 12),
        _StatusAndNotesSection(
          status: status,
          notesController: notesController,
          onStatusChanged: onStatusChanged,
        ),
      ],
    );
  }
}

class _CountryPairRow extends StatelessWidget {
  const _CountryPairRow({
    required this.countryController,
    required this.codeController,
  });

  final TextEditingController countryController;
  final TextEditingController codeController;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: countryController,
            textInputAction: TextInputAction.next,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            decoration: const InputDecoration(
              labelText: 'Country',
              border: OutlineInputBorder(),
            ),
            validator: (v) => TripFormFields.validateRequired(v, 'Country'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: codeController,
            textInputAction: TextInputAction.next,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            decoration: const InputDecoration(
              labelText: 'Code (JPN)',
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                (v == null || v.trim().length < 2) ? '2-3 chars' : null,
          ),
        ),
      ],
    );
  }
}

class _DatePairRow extends StatelessWidget {
  const _DatePairRow({
    required this.startController,
    required this.endController,
    required this.onPickStartDate,
    required this.onPickEndDate,
    required this.startDate,
    required this.endDate,
  });

  final TextEditingController startController;
  final TextEditingController endController;
  final VoidCallback onPickStartDate;
  final VoidCallback onPickEndDate;
  final DateTime? startDate;
  final DateTime? endDate;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            key: const ValueKey('trip-start-date-field'),
            controller: startController,
            readOnly: true,
            onTap: onPickStartDate,
            decoration: const InputDecoration(
              labelText: 'Start date',
              suffixIcon: Icon(Icons.calendar_today),
              border: OutlineInputBorder(),
            ),
            validator: (v) => TripFormFields.validateRequired(v, 'Start date'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            key: const ValueKey('trip-end-date-field'),
            controller: endController,
            readOnly: true,
            onTap: onPickEndDate,
            decoration: const InputDecoration(
              labelText: 'End date',
              suffixIcon: Icon(Icons.calendar_today),
              border: OutlineInputBorder(),
            ),
            validator: (_) =>
                TripFormFields.validateEndDate(startDate, endDate),
          ),
        ),
      ],
    );
  }
}

class _BudgetRatingRow extends StatelessWidget {
  const _BudgetRatingRow({
    required this.budgetController,
    required this.ratingController,
  });

  final TextEditingController budgetController;
  final TextEditingController ratingController;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: budgetController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            decoration: const InputDecoration(
              labelText: 'Budget (USD)',
              border: OutlineInputBorder(),
            ),
            validator: TripFormFields.validateBudget,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: ratingController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            decoration: const InputDecoration(
              labelText: 'Rating (1-5)',
              border: OutlineInputBorder(),
            ),
            validator: TripFormFields.validateRating,
          ),
        ),
      ],
    );
  }
}

class _StatusAndNotesSection extends StatelessWidget {
  const _StatusAndNotesSection({
    required this.status,
    required this.notesController,
    required this.onStatusChanged,
  });

  final TripStatus status;
  final TextEditingController notesController;
  final ValueChanged<TripStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<TripStatus>(
          initialValue: status,
          decoration: const InputDecoration(
            labelText: 'Status',
            border: OutlineInputBorder(),
          ),
          items: [
            for (final s in TripStatus.values)
              DropdownMenuItem(value: s, child: Text(s.label)),
          ],
          onChanged: (value) {
            if (value != null) onStatusChanged(value);
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: notesController,
          maxLines: 3,
          textInputAction: TextInputAction.done,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          decoration: const InputDecoration(
            labelText: 'Notes',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}
