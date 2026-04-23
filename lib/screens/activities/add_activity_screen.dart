import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../api/api_exception.dart';
import '../../models/activity.dart';
import '../../providers/activities_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';

class AddActivityScreen extends ConsumerStatefulWidget {
  const AddActivityScreen({super.key});

  @override
  ConsumerState<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends ConsumerState<AddActivityScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  ActivityType _type = ActivityType.steps;
  bool _submitting = false;

  @override
  void dispose() {
    _valueController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    try {
      final Activity activity = Activity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: _type,
        value: double.parse(_valueController.text.trim()),
        recordedAt: DateTime.now(),
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );
      await ref.read(activitiesControllerProvider.notifier).add(activity);
      if (!mounted) return;
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log activity')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _TypeSelector(
                  selected: _type,
                  onChanged: (ActivityType value) =>
                      setState(() => _type = value),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  controller: _valueController,
                  label: 'Value (${_type.unit})',
                  hint: 'Enter a number',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: _validateValue,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _noteController,
                  label: 'Note (optional)',
                  textInputAction: TextInputAction.done,
                ),
                const Spacer(),
                PrimaryButton(
                  label: 'Save',
                  isLoading: _submitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String? _validateValue(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Required';
    final double? parsed = double.tryParse(v);
    if (parsed == null || parsed <= 0) return 'Must be a positive number';
    return null;
  }
}

class _TypeSelector extends StatelessWidget {
  final ActivityType selected;
  final ValueChanged<ActivityType> onChanged;

  const _TypeSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ActivityType>(
      segments: ActivityType.values
          .map(
            (ActivityType t) => ButtonSegment<ActivityType>(
              value: t,
              label: Text(t.label),
            ),
          )
          .toList(growable: false),
      selected: <ActivityType>{selected},
      onSelectionChanged: (Set<ActivityType> set) => onChanged(set.first),
    );
  }
}
