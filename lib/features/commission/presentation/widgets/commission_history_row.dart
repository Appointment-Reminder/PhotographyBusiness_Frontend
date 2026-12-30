import 'package:flutter/material.dart';
import '../../../../core/Presentation/theme/app_colors.dart';
import '../../../../core/Presentation/theme/app_text_styles.dart';
import '../../../../core/Presentation/widgets/check_circle.dart';
import '../../../../core/Presentation/widgets/empty_circle.dart';
import '../../domain/commission_version.dart';

class CommissionHistoryRow extends StatelessWidget {
  final String from;
  final String amount;
  final CommissionStatus status;
  /// Null hides the action.
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const CommissionHistoryRow({
    super.key,
    required this.from,
    required this.amount,
    required this.status,
    this.onEdit,
    this.onDelete,
  });

  Widget _action(IconData icon, String tooltip, VoidCallback onTap) => IconButton(
        onPressed: onTap,
        tooltip: tooltip,
        icon: Icon(icon, size: 14, color: AppColors.mutedText),
        visualDensity: VisualDensity.compact,
      );

  @override
  Widget build(BuildContext context) {
    final isCurrent = status == CommissionStatus.current;
    final color = isCurrent ? AppColors.primaryText : AppColors.mutedText;
    final badge = switch (status) {
      CommissionStatus.current => 'Current',
      CommissionStatus.upcoming => 'Upcoming',
      CommissionStatus.past => null,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: isCurrent
            ? AppColors.primaryText.withValues(alpha: 0.05)
            : Colors.transparent,
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          isCurrent ? const CheckCircle() : const EmptyCircle(),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('from $from', style: AppTextStyles.mono12.copyWith(color: color)),
                if (badge != null)
                  Text(badge,
                      style: AppTextStyles.mono10.copyWith(color: color, letterSpacing: 1.2)),
              ],
            ),
          ),
          Text(amount,
              style: AppTextStyles.mono12.copyWith(color: color, fontWeight: FontWeight.w500)),
          const SizedBox(width: 8),
          if (onEdit != null) _action(Icons.edit_outlined, 'Edit', onEdit!),
          if (onDelete != null) _action(Icons.delete_outline, 'Delete', onDelete!),
        ],
      ),
    );
  }
}
