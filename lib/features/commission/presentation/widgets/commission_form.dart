import 'package:flutter/material.dart';
import '../../../../core/Presentation/theme/app_colors.dart';
import '../../../../core/Presentation/theme/app_text_styles.dart';
import '../../../../core/Presentation/widgets/category/commission_type_toggle.dart';
import '../../domain/commission_version.dart';
import '../commission_board_notifier.dart';

/// Adds a commission version, or corrects [editing]. Stays open with the message when the save is
/// refused.
class CommissionForm extends StatefulWidget {
  final Future<String?> Function(String amount, bool isPercentage, DateTime effectiveFrom)
      onSubmit;
  final VoidCallback onClose;
  final List<StartDateOption> startDates;
  final StartDateOption? initialStartDate;
  final String? pricesError;

  /// The version being corrected: its start date is shown and cannot change.
  final CommissionVersion? editing;

  const CommissionForm({
    super.key,
    required this.onSubmit,
    required this.onClose,
    this.startDates = const [],
    this.initialStartDate,
    this.pricesError,
    this.editing,
  });

  @override
  State<CommissionForm> createState() => _CommissionFormState();
}

class _CommissionFormState extends State<CommissionForm> {
  late final _amount =
      TextEditingController(text: widget.editing?.amount.toString() ?? '');
  late bool _isPercentage = widget.editing?.isPercentage ?? false;
  /// Index in [CommissionForm.startDates], or [_custom].
  late int _choice = widget.initialStartDate == null
      ? _custom
      : widget.startDates.indexOf(widget.initialStartDate!);
  static const _custom = -1;
  DateTime? _customDate;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _customDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _customDate = picked);
  }

  Future<void> _submit() async {
    final date = widget.editing?.effectiveFrom ??
        (_choice == _custom ? _customDate : widget.startDates[_choice].from);
    if (date == null) {
      setState(() => _error = 'Choose a start date');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.onSubmit(_amount.text, _isPercentage, date);
    if (!mounted) return;
    if (error == null) {
      widget.onClose();
      return;
    }
    setState(() {
      _saving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: AppColors.sidebarBg,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amount,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  style: AppTextStyles.mono12,
                  onSubmitted: (_) => _saving ? null : _submit(),
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CommissionTypeToggle(
                isPercent: _isPercentage,
                onChanged: (v) => setState(() => _isPercentage = v),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.editing case final version?)
            Text('From ${formatDate(version.effectiveFrom)}', style: AppTextStyles.monoMuted12)
          else ...[
            DropdownButtonFormField<int>(
              initialValue: _choice,
              isExpanded: true,
              style: AppTextStyles.mono12.copyWith(color: AppColors.primaryText),
              decoration: const InputDecoration(
                labelText: 'Start date',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              items: [
                for (final (i, option) in widget.startDates.indexed)
                  DropdownMenuItem(
                    value: i,
                    enabled: !option.isTaken,
                    child: Text(
                      '${option.amount} EUR · from ${formatDate(option.from)}'
                      '${option.isTaken ? ' · already set' : ''}',
                      overflow: TextOverflow.ellipsis,
                      style: option.isTaken
                          ? const TextStyle(color: AppColors.mutedText)
                          : null,
                    ),
                  ),
                const DropdownMenuItem(value: _custom, child: Text('Custom date')),
              ],
              onChanged: (v) => setState(() => _choice = v ?? _custom),
            ),
            if (_choice == _custom) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today, size: 12),
                label: Text(
                  _customDate == null ? 'Select date' : 'From ${formatDate(_customDate!)}',
                  style: AppTextStyles.mono12,
                ),
              ),
            ],
            if (widget.pricesError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Prices could not be loaded: ${widget.pricesError}',
                    style: AppTextStyles.muted12),
              ),
          ],
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: AppTextStyles.mono12.copyWith(color: Colors.red)),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: widget.onClose, child: const Text('Cancel')),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _saving ? null : _submit,
                child: Text(_saving ? 'Saving…' : (widget.editing == null ? 'Add' : 'Save')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
