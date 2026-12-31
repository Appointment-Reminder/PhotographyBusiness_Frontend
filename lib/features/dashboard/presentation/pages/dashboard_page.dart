import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:photography_business_frontend/core/Presentation/navigation/app_section.dart';
import 'package:photography_business_frontend/core/Presentation/theme/app_text_styles.dart';
import 'package:photography_business_frontend/core/utils/money_format.dart';
import 'package:photography_business_frontend/features/business/presentation/providers/member_providers.dart';
import '../../domain/entities/overview.dart';
import '../../domain/entities/timeframe.dart';
import '../providers/dashboard_providers.dart';
import '../providers/state/dashboard_view_state.dart';
import '../widgets/dashboard_styles.dart';
import '../widgets/member_cards.dart';
import '../widgets/overview_cards.dart';

final _long = DateFormat('d MMM yyyy');

/// Dashboard: the financial overview of the Selected Business over a Timeframe.
class DashboardPage extends ConsumerWidget {
  final int businessId;
  const DashboardPage({super.key, required this.businessId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(dashboardProvider);
    final data = async.valueOrNull;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Header(),
          const SizedBox(height: 24),
          if (async.hasError && !async.isLoading)
            _ErrorBanner(
              message: async.error.toString(),
              onRetry: () {
                ref.invalidate(businessMembersProvider(businessId));
                ref.invalidate(overviewProvider);
              },
            ),
          if (data == null && async.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (data != null) ...[
            if (async.isLoading) const LinearProgressIndicator(minHeight: 2),
            _Body(data: data),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.start,
      runSpacing: 16,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Business overview', style: AppTextStyles.heading24),
            const SizedBox(height: 4),
            Text('Track revenue, earnings, and your team\'s performance.', style: AppTextStyles.muted14),
          ],
        ),
        const _TimeframePicker(),
      ],
    );
  }
}

class _Body extends ConsumerWidget {
  final DashboardViewState data;
  const _Body({required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (data.unresolvedAddons > 0 || data.commissionsAboveBalance > 0) ...[
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (data.unresolvedAddons > 0)
              _AlertChip(
                icon: Icons.help_outline,
                label: '${data.unresolvedAddons} unresolved add-ons',
                onTap: () => navigateTo(ref, AppSection.appointments, SubView.appointmentList),
              ),
            if (data.commissionsAboveBalance > 0)
              _AlertChip(
                icon: Icons.warning_amber_rounded,
                label: '${data.commissionsAboveBalance} commissions above balance',
              ),
          ]),
          const SizedBox(height: 16),
        ],
        if (data.summary != null) ...[
          TeamSummaryCard(summary: data.summary!, data: data),
          const SizedBox(height: 16),
          if (data.ownerEarnings != null) ...[
            SizedBox(width: double.infinity, child: OwnerEarningsCard(card: data.ownerEarnings!, data: data)),
            const SizedBox(height: 16),
          ] else if (data.myEarnings != null) ...[
            SizedBox(width: double.infinity, child: EarningsCard(card: data.myEarnings!, data: data)),
            const SizedBox(height: 16),
          ],
        ],
        if (data.memberCards.isNotEmpty) ...[
          IncomeLegend(showsBusiness: data.summary != null),
          const SizedBox(height: 12),
          MemberCardsGrid(cards: data.memberCards),
          const SizedBox(height: 16),
        ],
        // The series is business-wide, so a photographer gets no chart.
        if (data.summary != null) _ChartPanel(data: data),
      ],
    );
  }
}

class _TimeframePicker extends ConsumerWidget {
  const _TimeframePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(timeframeProvider);
    final notifier = ref.read(timeframeProvider.notifier);

    return PopupMenuButton<TimeframePreset>(
      tooltip: 'Timeframe',
      onSelected: (p) async {
        if (p != TimeframePreset.custom) return notifier.selectPreset(p);
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          initialDateRange: DateTimeRange(start: t.start, end: t.end),
        );
        if (picked != null) notifier.selectCustom(picked.start, picked.end);
      },
      itemBuilder: (_) => [
        for (final p in TimeframePreset.values)
          CheckedPopupMenuItem(value: p, checked: t.preset == p, child: Text(p.label)),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: dashboardBoxDecoration,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.calendar_today_outlined, size: 16),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.preset.label, style: AppTextStyles.body.copyWith(fontSize: 12, fontWeight: FontWeight.w600)),
            Text('${shortDate.format(t.start)} – ${_long.format(t.end)}', style: AppTextStyles.muted12),
          ]),
          const SizedBox(width: 12),
          const Icon(Icons.keyboard_arrow_down, size: 18),
        ]),
      ),
    );
  }
}

class _ChartPanel extends ConsumerWidget {
  final DashboardViewState data;
  const _ChartPanel({required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bucket = ref.watch(bucketProvider);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: dashboardBoxDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Income over time', style: AppTextStyles.heading16),
                const SizedBox(height: 2),
                Text('Deposit and balance collected this period', style: AppTextStyles.muted12),
              ]),
            ),
            SegmentedButton<OverviewBucket>(
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: const [
                ButtonSegment(value: OverviewBucket.day, label: Text('Daily')),
                ButtonSegment(value: OverviewBucket.week, label: Text('Weekly')),
                ButtonSegment(value: OverviewBucket.month, label: Text('Monthly')),
              ],
              selected: {bucket},
              onSelectionChanged: (s) => ref.read(bucketChoiceProvider.notifier).select(s.single),
            ),
          ]),
          const SizedBox(height: 16),
          if (data.isEmpty)
            const SizedBox(height: 160, child: Center(child: Text('No activity in this period')))
          else if (data.chart.isEmpty)
            const SizedBox(height: 160, child: Center(child: Text('No chart data')))
          else
            _IncomeChart(points: data.chart, bucket: bucket),
        ],
      ),
    );
  }
}

class _AlertChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _AlertChip({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final avatar = Icon(icon, size: 16, color: const Color(0xFFB45309));
    const bg = Color(0xFFFEF3C7);
    if (onTap == null) return Chip(avatar: avatar, label: Text(label), backgroundColor: bg);
    return ActionChip(avatar: avatar, label: Text(label), backgroundColor: bg, onPressed: onTap);
  }
}

class _IncomeChart extends StatelessWidget {
  final List<SeriesPoint> points;
  final OverviewBucket bucket;
  const _IncomeChart({required this.points, required this.bucket});

  String _label(DateTime d) => switch (bucket) {
        OverviewBucket.day => DateFormat('d MMM').format(d),
        OverviewBucket.week => DateFormat('d MMM').format(d),
        OverviewBucket.month => DateFormat('MMM').format(d),
      };

  @override
  Widget build(BuildContext context) {
    final step = (points.length / 12).ceil().clamp(1, points.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 240,
          child: BarChart(BarChartData(
            gridData: const FlGridData(drawVerticalLine: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 48,
                  getTitlesWidget: (v, meta) =>
                      Text(formatAmount(v), style: AppTextStyles.monoMuted10),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (v, meta) {
                    final i = v.toInt();
                    if (i < 0 || i >= points.length || i % step != 0) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(_label(points[i].start), style: AppTextStyles.monoMuted10),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < points.length; i++)
                BarChartGroupData(x: i, barRods: [
                  BarChartRodData(
                    toY: points[i].depositIncome + points[i].balanceIncome,
                    width: points.length > 40 ? 6 : 14,
                    borderRadius: BorderRadius.zero,
                    rodStackItems: [
                      BarChartRodStackItem(0, points[i].depositIncome, depositColor),
                      BarChartRodStackItem(points[i].depositIncome,
                          points[i].depositIncome + points[i].balanceIncome, balanceColor),
                    ],
                  ),
                ]),
            ],
          )),
        ),
        const SizedBox(height: 12),
        const Row(children: [
          _Legend(color: depositColor, label: 'Deposit'),
          SizedBox(width: 16),
          _Legend(color: balanceColor, label: 'Balance'),
        ]),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 10, height: 10, color: color),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.muted.copyWith(fontSize: 12)),
      ]);
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          border: Border.all(color: badColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(children: [
          const Icon(Icons.error_outline, color: badColor),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ]),
      );
}
