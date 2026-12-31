import 'package:flutter/material.dart';
import 'package:photography_business_frontend/core/Presentation/theme/app_colors.dart';
import 'package:photography_business_frontend/core/Presentation/theme/app_text_styles.dart';
import 'package:photography_business_frontend/core/utils/money_format.dart';
import '../providers/state/dashboard_view_state.dart';
import 'dashboard_styles.dart';

/// A coloured square and an amount; the colour says who the money goes to.
class _Amount extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final bool bold;
  const _Amount(this.label, this.amount, this.color, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.body14.copyWith(fontWeight: bold ? FontWeight.w600 : null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          ColorSquare(color),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(formatAmount(amount), textAlign: TextAlign.right, style: style),
          ),
        ],
      ),
    );
  }
}

/// Total income of the Business, and how much of it each side gets.
class TeamSummaryCard extends StatelessWidget {
  final TeamSummary summary;
  final DashboardViewState data;
  const TeamSummaryCard({super.key, required this.summary, required this.data});

  @override
  Widget build(BuildContext context) {
    Widget figure(String label, double amount, {Color? color, Widget? below}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (color != null) ...[ColorSquare(color), const SizedBox(width: 8)],
            Text(label, style: AppTextStyles.muted14),
          ],
        ),
        const SizedBox(height: 8),
        Text(formatAmount(amount), style: AppTextStyles.heading24),
        if (below != null) ...[const SizedBox(height: 6), below],
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: dashboardBoxDecoration,
      child: Wrap(
        spacing: 64,
        runSpacing: 16,
        children: [
          figure(
            summary.totalIncome.label,
            summary.totalIncome.value.toDouble(),
            below: ChangeBadge(kpi: summary.totalIncome, data: data),
          ),
          figure('Business income', summary.business, color: businessColor),
          figure('Photographer income', summary.photographers, color: photographerColor),
        ],
      ),
    );
  }
}

/// What the two colours mean; a photographer only ever sees their own.
class IncomeLegend extends StatelessWidget {
  final bool showsBusiness;
  const IncomeLegend({super.key, required this.showsBusiness});

  @override
  Widget build(BuildContext context) {
    Widget item(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColorSquare(color),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.muted12),
      ],
    );
    return Wrap(
      spacing: 16,
      children: [
        if (showsBusiness) item(businessColor, 'Business income'),
        item(photographerColor, 'Photographer income'),
      ],
    );
  }
}

/// One card per Member, up to three side by side.
class MemberCardsGrid extends StatelessWidget {
  final List<MemberCard> cards;
  const MemberCardsGrid({super.key, required this.cards});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 16.0;
      final columns = constraints.maxWidth >= 1080 ? 3 : (constraints.maxWidth >= 700 ? 2 : 1);
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final card in cards) SizedBox(width: width, child: _MemberCardView(card))],
      );
    },
  );
}

class _MemberCardView extends StatelessWidget {
  final MemberCard card;
  const _MemberCardView(this.card);

  @override
  Widget build(BuildContext context) {
    // The owner's and Unassigned cards have no photographer lines but keep their
    // room, so every card is the same size.
    Widget photographerLine(String label, double amount, {bool bold = false}) => Visibility(
      visible: card.showsPhotographer,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: _Amount(label, amount, photographerColor, bold: bold),
    );

    List<Widget> section(String title, double business, double photographer) => [
      const SizedBox(height: 8),
      Text(title, style: AppTextStyles.muted12),
      if (card.showsBusiness) _Amount('Business commission', business, businessColor),
      photographerLine('Photographer income', photographer),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: dashboardBoxDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 32,
            child: Row(
              children: [
                if (!card.isUnassigned) ...[
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.TNB_greyText,
                    child: Text(card.initials, style: const TextStyle(fontSize: 11, color: Colors.white)),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(card.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.heading16),
                ),
                if (card.isOwner) Text('Owner', style: AppTextStyles.muted12),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 24,
            children: [
              Text('${card.done} done', style: AppTextStyles.body14),
              Text('${card.booked} booked', style: AppTextStyles.body14),
            ],
          ),
          const Divider(height: 24),
          if (card.showsBusiness) _Amount('Deposit income', card.deposit, businessColor),
          ...section('Appointments', card.appointmentBusiness, card.appointmentPhotographer),
          ...section('Add-ons', card.addonsBusiness, card.addonsPhotographer),
          const Divider(height: 24),
          if (card.showsBusiness) _Amount('Total business', card.totalBusiness, businessColor, bold: true),
          photographerLine('Total photographer', card.totalPhotographer, bold: true),
        ],
      ),
    );
  }
}
