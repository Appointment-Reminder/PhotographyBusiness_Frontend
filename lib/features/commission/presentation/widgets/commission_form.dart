import 'package:flutter/material.dart';
import '../../../../core/Presentation/theme/app_colors.dart';
import '../../../../core/Presentation/theme/app_text_styles.dart';
import '../../../../core/Presentation/widgets/category/commission_type_toggle.dart';
import '../commission_board_notifier.dart';

/// Adds a commission version. Stays open with the message when the save is
/// refused.
class CommissionForm extends StatefulWidget {
  final Future<String?> Function(String amount, bool isPercentage, DateTime effectiveFrom)
      onSubmit;
  final VoidCallback onClose;

  const CommissionForm({super.key, required this.onSubmit, required this.onClose});

  @override
  State<CommissionForm> createState() => _CommissionFormState();
}

class _CommissionFormState extends State<CommissionForm> {
  final _amount = TextEditingController();
  bool _isPercentage = false;
  DateTime? _date;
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
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    final date = _date;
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
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today, size: 12),
            label: Text(
              _date == null ? 'Select start date' : 'From ${formatDate(_date!)}',
              style: AppTextStyles.mono12,
            ),
          ),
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
                child: Text(_saving ? 'Saving…' : 'Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
