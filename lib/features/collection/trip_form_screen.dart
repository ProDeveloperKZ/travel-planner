import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import 'collection_model.dart';
import 'trip.dart';
import 'widgets/trip_form_fields.dart';

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({
    super.key,
    this.existing,
    this.initialCountry,
    this.initialCountryCode,
  });

  final Trip? existing;
  final String? initialCountry;
  final String? initialCountryCode;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _countryController;
  late final TextEditingController _codeController;
  late final TextEditingController _startController;
  late final TextEditingController _endController;
  late final TextEditingController _budgetController;
  late final TextEditingController _ratingController;
  late final TextEditingController _notesController;

  late DateTime _startDate;
  late DateTime _endDate;
  late TripStatus _status;
  bool _dirty = false;
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final now = DateTime.now();
    _startDate = e?.startDate ?? DateTime(now.year, now.month, now.day + 7);
    _endDate = e?.endDate ?? _startDate.add(const Duration(days: 5));
    _status = e?.status ?? TripStatus.planned;

    _titleController = TextEditingController(text: e?.title ?? '');
    _countryController = TextEditingController(
      text: e?.country ?? widget.initialCountry ?? '',
    );
    _codeController = TextEditingController(
      text: e?.countryCode ?? widget.initialCountryCode ?? '',
    );
    _startController = TextEditingController(
      text: Trip.formatIsoDate(_startDate),
    );
    _endController = TextEditingController(text: Trip.formatIsoDate(_endDate));
    _budgetController = TextEditingController(
      text: e != null ? e.budget.toStringAsFixed(0) : '1500',
    );
    _ratingController = TextEditingController(
      text: (e?.rating ?? 5).toString(),
    );
    _notesController = TextEditingController(text: e?.notes ?? '');

    for (final c in [
      _titleController,
      _countryController,
      _codeController,
      _budgetController,
      _ratingController,
      _notesController,
    ]) {
      c.addListener(_markDirty);
    }
  }

  void _markDirty() {
    if (!_dirty) {
      setState(() => _dirty = true);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _titleController,
      _countryController,
      _codeController,
      _startController,
      _endController,
      _budgetController,
      _ratingController,
      _notesController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dirty = true;
      if (isStart) {
        _startDate = picked;
        _startController.text = Trip.formatIsoDate(picked);
      } else {
        _endDate = picked;
        _endController.text = Trip.formatIsoDate(picked);
      }
    });
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final draft = Trip(
      id: widget.existing?.id ?? '',
      title: _titleController.text.trim(),
      country: _countryController.text.trim(),
      countryCode: _codeController.text.trim().toUpperCase(),
      startDate: _startDate,
      endDate: _endDate,
      budget: double.parse(_budgetController.text.trim()),
      status: _status,
      rating: int.parse(_ratingController.text.trim()),
      notes: _notesController.text.trim(),
    );

    final model = context.read<CollectionModel>();
    try {
      final result = widget.existing == null
          ? await model.createTrip(draft)
          : await model.updateTrip(draft);
      if (!mounted) return;
      _saved = true;
      Navigator.of(context).pop(result);
    } on DuplicateTripException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your unsaved trip edits will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      _saved = true;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return PopScope<Trip>(
      canPop: !_dirty || _saved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _dirty && !_saved) unawaited(_confirmDiscard());
      },
      child: Scaffold(
        appBar: AppBar(title: Text(isEdit ? 'Edit trip' : 'New trip')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TripFormFields(
                  titleController: _titleController,
                  countryController: _countryController,
                  codeController: _codeController,
                  startController: _startController,
                  endController: _endController,
                  budgetController: _budgetController,
                  ratingController: _ratingController,
                  notesController: _notesController,
                  status: _status,
                  startDate: _startDate,
                  endDate: _endDate,
                  onStatusChanged: (s) => setState(() {
                    _status = s;
                    _dirty = true;
                  }),
                  onPickStartDate: () => unawaited(_pickDate(isStart: true)),
                  onPickEndDate: () => unawaited(_pickDate(isStart: false)),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  key: const ValueKey('save-trip-button'),
                  onPressed: _saving ? null : () => unawaited(_save()),
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEdit ? 'Save changes' : 'Create trip'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
