/// The earnings cards, and the other overview cards the Dashboard does not show
/// at the moment, kept so they can be shown again.
library;

import 'package:flutter/material.dart';
import 'package:photography_business_frontend/core/Presentation/theme/app_colors.dart';
import 'package:photography_business_frontend/core/Presentation/theme/app_text_styles.dart';
import 'package:photography_business_frontend/core/utils/money_format.dart';
import '../providers/state/dashboard_view_state.dart';
import 'dashboard_styles.dart';

/// Lays children side by side with the given flex when wide, stacked when narrow.
class CardRow extends StatelessWidget {
  final List<(int flex, Widget child)> items;
  const CardRow(this.items, {super.key});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: LayoutBuilder(builder: (context, c) {
        if (c.maxWidth < 760) {
          return Column(children: [
            for (final (i, it) in items.indexed) ...[
              if (i > 0) const SizedBox(height: 16),
              SizedBox(width: double.infinity, child: it.$2),
            ],
          ]);
        }
        return IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final (i, it) in items.indexed) ...[
              if (i > 0) const SizedBox(width: 16),
              Expanded(flex: it.$1, child: it.$2),
            ],
          ]),
        );
      }),
    );
  }
}

class StatCard extends StatelessWidget {
  final Kpi kpi;
  final DashboardViewState data;
  const StatCard({super.key, required this.kpi, required this.data});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: dashboardBoxDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(kpi.label, style: AppTextStyles.muted14),
            const SizedBox(height: 8),
            Text(formatAmount(kpi.value), style: AppTextStyles.heading24),
            const SizedBox(height: 6),
            ChangeBadge(kpi: kpi, data: data),
          ],
        ),
      );
}

class EarningsCard extends StatelessWidget {
  final SplitKpi card;
  final DashboardViewState data;
  const EarningsCard({super.key, required this.card, required this.data});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: dashboardBoxDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(card.kpi.label, style: AppTextStyles.muted14),
            const SizedBox(height: 8),
            Text(formatAmount(card.kpi.value), style: AppTextStyles.heading24),
            const SizedBox(height: 6),
            ChangeBadge(kpi: card.kpi, data: data),
            const SizedBox(height: 16),
            _SplitBar(split: card.split),
            const SizedBox(height: 12),
            _SplitLegend(split: card.split),
            if (card.mismatch) const _MismatchNote(),
          ],
        ),
      );
}

/// The owner's earnings: the total on top, then own shoots, each other Member's share and the deposit.
class OwnerEarningsCard extends StatelessWidget {
  final OwnerEarnings card;
  final DashboardViewState data;
  const OwnerEarningsCard({super.key, required this.card, required this.data});

  static const _memberColors = [addonsColor, balanceColor, Color(0xFF52525B)];

  @override
  Widget build(BuildContext context) {
    final slices = [
      ('My shooting', card.myShooting, sessionColor),
      for (final (i, m) in card.members.indexed) ('${m.name} shooting', m.amount, _memberColors[i % _memberColors.length]),
      ('Deposit', card.deposit, depositColor),
    ];
    final sum = card.sum;

    Widget line((String, double, Color) slice) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: slice.$3, shape: BoxShape.circle)),
            const SizedBox(width: 10),
            Expanded(child: Text(slice.$1, style: AppTextStyles.body14)),
            SizedBox(
              width: 80,
              child: Text(formatAmount(slice.$2), textAlign: TextAlign.right, style: AppTextStyles.body14),
            ),
          ]),
        );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: dashboardBoxDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(card.total.label, style: AppTextStyles.muted14),
          const SizedBox(height: 8),
          Text(formatAmount(card.total.value), style: AppTextStyles.heading24),
          const SizedBox(height: 6),
          ChangeBadge(kpi: card.total, data: data),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: sum <= 0
                  ? const ColoredBox(color: addonsColor)
                  : Row(children: [
                      for (final sl in slices.where((s) => s.$2 > 0))
                        Expanded(flex: (sl.$2 / sum * 1000).round().clamp(1, 1000), child: ColoredBox(color: sl.$3)),
                    ]),
            ),
          ),
          const SizedBox(height: 8),
          for (final sl in slices) line(sl),
          if (card.mismatch) const _MismatchNote(),
        ],
      ),
    );
  }
}

class TotalIncomeCard extends StatelessWidget {
  final SplitKpi card;
  final DashboardViewState data;
  const TotalIncomeCard({super.key, required this.card, required this.data});

  @override
  Widget build(BuildContext context) {
    final s = card.split;
    Widget line(Color color, String label, double amount) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: AppTextStyles.body14)),
            Text('${(s.share(amount) * 100).round()}%', style: AppTextStyles.muted12),
            const SizedBox(width: 20),
            SizedBox(
              width: 80,
              child: Text(formatAmount(amount), textAlign: TextAlign.right, style: AppTextStyles.body14),
            ),
          ]),
        );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: dashboardBoxDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(card.kpi.label, style: AppTextStyles.muted14),
          const SizedBox(height: 8),
          Text(formatAmount(card.kpi.value), style: AppTextStyles.heading24),
          const SizedBox(height: 6),
          ChangeBadge(kpi: card.kpi, data: data),
          const SizedBox(height: 16),
          _SplitBar(split: s),
          const SizedBox(height: 8),
          line(depositColor, 'Deposit', s.deposit),
          line(sessionColor, 'Shooting session', s.session),
          line(addonsColor, 'Add-ons', s.addons),
          if (card.mismatch) const _MismatchNote(),
        ],
      ),
    );
  }
}

class _MismatchNote extends StatelessWidget {
  const _MismatchNote();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text('The breakdown does not add up to the total.',
            style: AppTextStyles.muted12.copyWith(color: badColor)),
      );
}

/// Deposit / Shooting session / Add-ons as one proportional bar; a neutral track when all are 0.
class _SplitBar extends StatelessWidget {
  final IncomeSplit split;
  const _SplitBar({required this.split});

  @override
  Widget build(BuildContext context) {
    final parts = [
      (split.deposit, depositColor),
      (split.session, sessionColor),
      (split.addons, addonsColor),
    ].where((p) => p.$1 > 0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 8,
        child: split.sum == 0
            ? const ColoredBox(color: addonsColor)
            : Row(children: [
                for (final p in parts) Expanded(flex: (split.share(p.$1) * 1000).round().clamp(1, 1000), child: ColoredBox(color: p.$2)),
              ]),
      ),
    );
  }
}

class _SplitLegend extends StatelessWidget {
  final IncomeSplit split;
  const _SplitLegend({required this.split});

  @override
  Widget build(BuildContext context) {
    Widget item(Color color, String label, double amount) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: AppTextStyles.muted12)),
            ]),
            const SizedBox(height: 2),
            Text(formatAmount(amount), style: AppTextStyles.body14.copyWith(fontWeight: FontWeight.w600)),
          ]),
        );
    return Row(children: [
      item(depositColor, 'Deposit', split.deposit),
      item(sessionColor, 'Session', split.session),
      item(addonsColor, 'Add-ons', split.addons),
    ]);
  }
}

class MembersTable extends StatelessWidget {
  final List<MemberResult> rows;
  const MembersTable({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    final header = AppTextStyles.monoMuted10.copyWith(letterSpacing: 1.4);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingTextStyle: header,
        columns: const [
          DataColumn(label: Text('MEMBER')),
          DataColumn(label: Text('INCOME'), numeric: true),
          DataColumn(label: Text('APPOINTMENTS'), numeric: true),
          DataColumn(label: Text('COMMISSION EARNED'), numeric: true),
          DataColumn(label: Text('COMMISSION RATE'), numeric: true),
        ],
        rows: [
          for (final m in rows)
            DataRow(cells: [
              DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                if (!m.isUnassigned) ...[
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.TNB_greyText,
                    child: Text(m.initials, style: const TextStyle(fontSize: 10, color: Colors.white)),
                  ),
                  const SizedBox(width: 10),
                ],
                Text(m.name),
              ])),
              DataCell(Text(formatAmount(m.income))),
              DataCell(Text('${m.appointmentsMade}')),
              DataCell(Text(formatAmount(m.commissionEarned))),
              DataCell(Text(m.commissionRate == null ? '—' : '${(m.commissionRate! * 100).round()}%')),
            ]),
        ],
      ),
    );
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
