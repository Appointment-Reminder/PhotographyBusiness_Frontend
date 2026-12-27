import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/Presentation/theme/app_colors.dart';
import '../../../../core/Presentation/theme/app_text_styles.dart';
import '../../../../core/Presentation/widgets/section_label.dart';
import '../../../../core/utils/money_format.dart';
import '../../../package/presentation/widgets/PackageAndPricingWidgets/molecule/column_header.dart';
import '../../domain/commission_source.dart';
import '../../domain/commission_version.dart';
import '../commission_board_notifier.dart';
import '../commission_providers.dart';
import 'commission_form.dart';
import 'commission_history_row.dart';

String commissionLabel(CommissionVersion v) =>
    '${formatAmount(v.amount)} ${v.isPercentage ? '%' : 'EUR'}';

/// The Package or Add-on column and the commission history column, for one
/// Member.
class CommissionColumns extends ConsumerStatefulWidget {
  final CommissionBoardProvider provider;
  final int memberId;
  final String itemLabel;

  /// Shown for an item the Member has no commission in effect on.
  final String noneLabel;

  /// Shown above the items, e.g. the Packages | Add-ons switch.
  final Widget header;

  /// Whether commissions can be added, corrected and deleted (owner or admin).
  final bool canManage;

  const CommissionColumns({
    super.key,
    required this.provider,
    required this.memberId,
    required this.itemLabel,
    required this.noneLabel,
    required this.header,
    required this.canManage,
  });

  @override
  ConsumerState<CommissionColumns> createState() => _CommissionColumnsState();
}

class _CommissionColumnsState extends ConsumerState<CommissionColumns> {
  bool _adding = false;
  CommissionVersion? _editing;

  void _closeForm() => setState(() {
        _adding = false;
        _editing = null;
      });

  @override
  void initState() {
    super.initState();
    _showMember();
  }

  @override
  void didUpdateWidget(covariant CommissionColumns oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.memberId != widget.memberId || oldWidget.provider != widget.provider) {
      _adding = false;
      _editing = null;
      _showMember();
    }
  }

  void _showMember() => Future.microtask(() {
        if (mounted) ref.read(widget.provider.notifier).showMember(widget.memberId);
      });

  void _selectItem(int itemId) {
    _closeForm();
    ref.read(widget.provider.notifier).showItem(itemId);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(widget.provider);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.active,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.hardEdge,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _buildItems(s)),
          const VerticalDivider(width: 1, thickness: 1, color: AppColors.border),
          Expanded(child: _buildHistory(s)),
        ],
      ),
    );
  }

  Widget _buildItems(CommissionBoardState s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(child: SectionLabel(widget.itemLabel)),
              widget.header,
            ],
          ),
        ),
        for (final error in {s.error, s.currentError}.nonNulls)
          _message(error),
        Expanded(
          child: s.items.isEmpty
              ? Center(
                  child: s.loadingItems
                      ? const CircularProgressIndicator()
                      : Text('No ${widget.itemLabel.toLowerCase()}s yet',
                          style: AppTextStyles.muted12),
                )
              : ListView.builder(
                  itemCount: s.items.length,
                  itemBuilder: (context, i) => _buildItem(s, s.items[i]),
                ),
        ),
      ],
    );
  }

  Widget _buildItem(CommissionBoardState s, CommissionItem item) {
    final current = s.current;
    final version = current?[item.id];
    final label = current == null
        ? '—'
        : version == null
            ? widget.noneLabel
            : commissionLabel(version);
    return Material(
      color: item.id == s.itemId
          ? AppColors.primaryText.withValues(alpha: 0.05)
          : Colors.transparent,
      child: InkWell(
        onTap: () => _selectItem(item.id),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name,
                        style: AppTextStyles.body14.copyWith(fontWeight: FontWeight.w500)),
                    if (item.subtitle != null)
                      Text(item.subtitle!, style: AppTextStyles.muted12),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(label, style: AppTextStyles.mono12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistory(CommissionBoardState s) {
    final canAdd = s.itemId != null && !s.loadingHistory;
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColumnHeader('Commission history',
            onAdd: canAdd && widget.canManage
                ? () => setState(() {
                      // "+" always means add: leave edit mode if active.
                      _adding = _editing != null || !_adding;
                      _editing = null;
                    })
                : null),
        if (s.historyError != null) _message(s.historyError!),
        Expanded(
          child: s.loadingHistory
              ? const Center(child: CircularProgressIndicator())
              : s.history.isEmpty
                  ? Center(
                      child: s.historyError == null
                          ? Text('No commission yet', style: AppTextStyles.muted12)
                          : const SizedBox.shrink(),
                    )
                  : ListView.builder(
                      itemCount: s.history.length,
                      itemBuilder: (context, i) {
                        final version = s.history[i];
                        return CommissionHistoryRow(
                          from: formatDate(version.effectiveFrom),
                          amount: commissionLabel(version),
                          status: s.statusOf(version, now),
                          onEdit: widget.canManage
                              ? () => setState(() {
                                    _adding = false;
                                    _editing = version;
                                  })
                              : null,
                          onDelete:
                              widget.canManage ? () => _confirmDelete(version) : null,
                        );
                      },
                    ),
        ),
        if (_adding || _editing != null) _buildForm(s),
      ],
    );
  }

  Future<void> _confirmDelete(CommissionVersion version) async {
    final provider = widget.provider;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete commission?'),
        content: Text('The commission from ${formatDate(version.effectiveFrom)} '
            '(${commissionLabel(version)}) will be removed. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    // The dialog names a version of the Member and item it was opened on.
    if (ok != true || !mounted || provider != widget.provider) return;
    final messenger = ScaffoldMessenger.of(context);
    final error = await ref.read(provider.notifier).remove(version);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    } else if (mounted && _editing?.id == version.id) {
      _closeForm();
    }
  }

  Widget _buildForm(CommissionBoardState s) {
    final notifier = ref.read(widget.provider.notifier);
    final editing = _editing;
    return CommissionForm(
      key: ValueKey((s.memberId, s.itemId, editing?.id)),
      editing: editing,
      startDates: s.startDates,
      initialStartDate: s.defaultStartDate,
      pricesError: s.pricesError,
      onSubmit: (amount, isPercentage, effectiveFrom) => editing == null
          ? notifier.add(
              amount: amount,
              isPercentage: isPercentage,
              effectiveFrom: effectiveFrom,
            )
          : notifier.correct(editing, amount: amount, isPercentage: isPercentage),
      onClose: _closeForm,
    );
  }

  Widget _message(String text) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Text(text, style: AppTextStyles.muted12.copyWith(color: Colors.red)),
      );
}
