import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:photography_business_frontend/core/Presentation/theme/app_colors.dart';
import 'package:photography_business_frontend/core/Presentation/theme/app_text_styles.dart';
import 'package:photography_business_frontend/core/utils/money_format.dart';
import '../providers/state/dashboard_view_state.dart';

const goodColor = Color(0xFF16A34A);
const badColor = Color(0xFFDC2626);
const depositColor = Color(0xFF18181B);
const sessionColor = Color(0xFF9DB5A0);
const addonsColor = Color(0xFFD4D4D8);
const balanceColor = Color(0xFFA1A1AA);

/// Who the money goes to; used by the summary, the legend and the Member cards.
const businessColor = Color(0xFF2563EB);
const photographerColor = Color(0xFFEA580C);

final shortDate = DateFormat('d MMM');

final dashboardBoxDecoration = BoxDecoration(
  color: Colors.white,
  border: Border.all(color: AppColors.border),
  borderRadius: BorderRadius.circular(8),
);

Color _toneColor(ChangeTone tone) => switch (tone) {
      ChangeTone.good => goodColor,
      ChangeTone.bad => badColor,
      ChangeTone.neutral => AppColors.mutedText,
    };

/// The change badge and previous-range caption under a figure; nothing when the card has none.
class ChangeBadge extends StatelessWidget {
  final Kpi kpi;
  final DashboardViewState data;
  const ChangeBadge({super.key, required this.kpi, required this.data});

  @override
  Widget build(BuildContext context) {
    final delta = kpi.deltaAmount;
    if (delta != null) {
      final prefix = delta == 0 ? '' : (delta > 0 ? 'Up ' : 'Down ');
      return Text('$prefix${formatAmount(delta.abs())} from last period',
          style: AppTextStyles.muted.copyWith(fontSize: 11, color: _toneColor(kpi.tone)));
    }
    if (!kpi.showChange) return const SizedBox.shrink();
    final change = kpi.changePercent;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        change == null ? '—' : '${change > 0 ? '+' : ''}${change.toStringAsFixed(1)}%',
        style: AppTextStyles.body.copyWith(fontSize: 13, color: _toneColor(kpi.tone), fontWeight: FontWeight.w600),
      ),
      if (data.previousFrom != null && data.previousTo != null)
        Text('vs ${shortDate.format(data.previousFrom!)} – ${shortDate.format(data.previousTo!)}',
            style: AppTextStyles.muted.copyWith(fontSize: 11)),
    ]);
  }
}

class DashboardPanel extends StatelessWidget {
  final String title;
  final Widget child;
  const DashboardPanel({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: dashboardBoxDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.heading16),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );
}

