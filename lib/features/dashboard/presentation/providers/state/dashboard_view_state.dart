import 'package:equatable/equatable.dart';
import '../../../../business/domain/entities/business_member.dart';
import '../../../../business/domain/entities/business_role.dart';
import '../../../domain/entities/overview.dart';

enum ChangeTone { good, bad, neutral }

class Kpi extends Equatable {
  final String label;
  final num value;

  /// Whether to show a change badge (and the previous-range caption) at all.
  final bool showChange;

  /// Percent change versus the previous period; null when the previous figure was zero.
  final double? changePercent;
  final ChangeTone tone;

  /// Amount change versus the previous period, for cards that show one; null otherwise.
  final double? deltaAmount;

  const Kpi({
    required this.label,
    required this.value,
    this.showChange = false,
    this.changePercent,
    this.tone = ChangeTone.neutral,
    this.deltaAmount,
  });

  @override
  List<Object?> get props => [label, value, showChange, changePercent, tone, deltaAmount];
}

/// An amount split by Income source: Deposit, Shooting session and Add-ons.
class IncomeSplit extends Equatable {
  final double deposit;
  final double session;
  final double addons;

  const IncomeSplit({required this.deposit, required this.session, required this.addons});

  double get sum => deposit + session + addons;

  /// [amount] as a fraction of the three slices together; 0 when they are all 0.
  double share(double amount) => sum == 0 ? 0 : amount / sum;

  @override
  List<Object?> get props => [deposit, session, addons];
}

/// A card that also shows its Income source split.
class SplitKpi extends Equatable {
  final Kpi kpi;
  final IncomeSplit split;

  const SplitKpi(this.kpi, this.split);

  /// The slices do not add up to the card's total.
  bool get mismatch => (split.sum - kpi.value).abs() > 0.005;

  @override
  List<Object?> get props => [kpi, split];
}

/// One other Member's slice of the owner's earnings: the Business's share of their shoots.
class MemberSlice extends Equatable {
  final String name;
  final double amount;

  const MemberSlice(this.name, this.amount);

  @override
  List<Object?> get props => [name, amount];
}

/// The owner's "My earnings": the Business's take, split into their own shoots,
/// the Business's share of each other Member's shoots, and the Business's share of deposits.
class OwnerEarnings extends Equatable {
  final Kpi total;
  final double myShooting;
  final List<MemberSlice> members;
  final double deposit;

  const OwnerEarnings({required this.total, required this.myShooting, required this.members, required this.deposit});

  double get sum => myShooting + members.fold(0.0, (a, m) => a + m.amount) + deposit;

  /// The slices do not add up to the total.
  bool get mismatch => (sum - total.value).abs() > 0.005;

  @override
  List<Object?> get props => [total, myShooting, members, deposit];
}

class MemberResult extends Equatable {
  final String name;
  final String initials;
  final double income;
  final int appointmentsMade;
  final double commissionEarned;

  /// The backend's commission rate for the Member; null when it has none.
  final double? commissionRate;

  /// Appointments with no photographer yet.
  final bool isUnassigned;

  const MemberResult({
    required this.name,
    required this.initials,
    required this.income,
    required this.appointmentsMade,
    required this.commissionEarned,
    required this.commissionRate,
    this.isUnassigned = false,
  });

  @override
  List<Object?> get props =>
      [name, initials, income, appointmentsMade, commissionEarned, commissionRate, isUnassigned];
}

/// The whole Business's Total income, split between the Business and its photographers.
class TeamSummary extends Equatable {
  final Kpi totalIncome;
  final double business;
  final double photographers;

  const TeamSummary({required this.totalIncome, required this.business, required this.photographers});

  @override
  List<Object?> get props => [totalIncome, business, photographers];
}

/// What one Member brought to the Business over the Timeframe.
class MemberCard extends Equatable {
  final String name;
  final String initials;
  final bool isOwner;
  final bool isUnassigned;
  final int done;
  final int booked;

  /// Deposits all stay with the Business.
  final double deposit;
  final double appointmentBusiness;
  final double appointmentPhotographer;
  final double addonsBusiness;
  final double addonsPhotographer;

  /// False for a photographer, who sees only what they earn.
  final bool showsBusiness;

  const MemberCard({
    required this.name,
    required this.initials,
    required this.isOwner,
    required this.isUnassigned,
    required this.done,
    required this.booked,
    required this.deposit,
    required this.appointmentBusiness,
    required this.appointmentPhotographer,
    required this.addonsBusiness,
    required this.addonsPhotographer,
    required this.showsBusiness,
  });

  double get totalBusiness => deposit + appointmentBusiness + addonsBusiness;
  double get totalPhotographer => appointmentPhotographer + addonsPhotographer;

  /// The owner pays themselves no commission, and nobody shoots the unassigned ones.
  bool get showsPhotographer => !isOwner && !isUnassigned;

  bool get hasActivity => done != 0 || booked != 0 || totalBusiness != 0 || totalPhotographer != 0;

  @override
  List<Object?> get props => [
        name,
        initials,
        isOwner,
        isUnassigned,
        done,
        booked,
        deposit,
        appointmentBusiness,
        appointmentPhotographer,
        addonsBusiness,
        addonsPhotographer,
        showsBusiness,
      ];
}

/// What the Dashboard page renders, with no further logic. Whatever the
/// backend returned null or empty is simply absent here.
class DashboardViewState extends Equatable {
  /// Null without business figures (a photographer).
  final TeamSummary? summary;
  final List<MemberCard> memberCards;

  final SplitKpi? myEarnings;
  final OwnerEarnings? ownerEarnings;
  final SplitKpi? totalIncome;
  final Kpi? bookedRevenue;
  final Kpi? appointments;
  final Kpi? appointmentsBooked;
  final Kpi? averageAppointmentValue;

  final DateTime? previousFrom;
  final DateTime? previousTo;
  final List<SeriesPoint> chart;

  /// Empty when it would only list one Member.
  final List<MemberResult> members;
  final int unresolvedAddons;
  final int commissionsAboveBalance;

  /// No activity in the period: every figure and every chart bucket is zero.
  final bool isEmpty;

  const DashboardViewState({
    this.summary,
    this.memberCards = const [],
    this.myEarnings,
    this.ownerEarnings,
    this.totalIncome,
    this.bookedRevenue,
    this.appointments,
    this.appointmentsBooked,
    this.averageAppointmentValue,
    this.previousFrom,
    this.previousTo,
    required this.chart,
    required this.members,
    required this.unresolvedAddons,
    required this.commissionsAboveBalance,
    required this.isEmpty,
  });

  factory DashboardViewState.fromOverview(Overview o, {List<BusinessMember> team = const []}) {
    final b = o.business;
    final c = o.comparison;
    final me = _myRow(o, b);

    Kpi? row(String label, num Function(MemberRow) f) =>
        me == null ? null : Kpi(label: label, value: f(me));

    final isOwner = b?.ownerTake != null;
    final myEarnings = me == null || isOwner
        ? null
        : SplitKpi(
            Kpi(label: 'My earnings', value: me.commissionEarned),
            IncomeSplit(deposit: me.commissionDeposit, session: me.commissionShooting, addons: me.commissionAddons),
          );

    final ownerEarnings = isOwner ? _ownerEarnings(o, b!, c, me) : null;

    final businessSplit = b == null
        ? null
        : IncomeSplit(deposit: b.depositIncome, session: b.shootingIncome, addons: b.addonsIncome);

    final bookedRevenue = b != null
        ? _kpi('Booked revenue', b.bookedRevenue, c, c?.bookedRevenueChange, goodWhenUp: true)
        : row('Booked revenue', (m) => m.bookedRevenue);
    final appointments = b != null
        ? _kpi('Appointments made', b.appointmentsMade, c, c?.appointmentsMadeChange, goodWhenUp: true)
        : row('Appointments made', (m) => m.appointmentsMade);
    final appointmentsBooked = b != null
        ? _kpi('Appointments booked', b.appointmentsBooked, c, c?.appointmentsBookedChange, goodWhenUp: true)
        : row('Appointments booked', (m) => m.appointmentsBooked);
    final averageValue = b != null
        ? _averageValue(b, c)
        : row('Average appointment value', (m) => m.averageAppointmentValue);

    final chart = o.series ?? const <SeriesPoint>[];
    final values = <num>[
      if (myEarnings != null) myEarnings.kpi.value,
      if (ownerEarnings != null) ownerEarnings.total.value,
      if (b != null) ...[
        b.totalIncome,
        b.bookedRevenue,
        b.appointmentsMade,
        b.appointmentsBooked,
      ],
      if (b == null && bookedRevenue != null) bookedRevenue.value,
      if (b == null && appointments != null) appointments.value,
      if (b == null && appointmentsBooked != null) appointmentsBooked.value,
    ];
    final noActivity = values.every((v) => v == 0) &&
        chart.every((p) => p.depositIncome == 0 && p.balanceIncome == 0);

    final summary = b == null
        ? null
        : TeamSummary(
            totalIncome: _kpi('Total income', b.totalIncome, c, c?.totalIncomeChange, goodWhenUp: true),
            business: b.totalIncome - b.photographerShare,
            photographers: b.photographerShare,
          );

    return DashboardViewState(
      summary: summary,
      memberCards: b == null
          ? [if (me != null) _card(me, showsBusiness: false)]
          : _memberCards(o.members, team),
      myEarnings: myEarnings,
      ownerEarnings: ownerEarnings,
      totalIncome: b == null
          ? null
          : SplitKpi(_kpi('Total income', b.totalIncome, c, c?.totalIncomeChange, goodWhenUp: true), businessSplit!),
      bookedRevenue: bookedRevenue,
      appointments: appointments,
      appointmentsBooked: appointmentsBooked,
      averageAppointmentValue: averageValue,
      previousFrom: c?.previousFrom,
      previousTo: c?.previousTo,
      chart: chart,
      members: _members(o.members),
      unresolvedAddons: b?.unresolvedAddons ?? 0,
      commissionsAboveBalance: b?.commissionsAboveBalance ?? 0,
      isEmpty: noActivity,
    );
  }

  /// Photographers always have a card; anyone else only with activity (an inactive
  /// photographer counts as anyone else). Highest Business total first, Unassigned last.
  static List<MemberCard> _memberCards(List<MemberRow> rows, List<BusinessMember> team) {
    final byId = {for (final m in team) m.id: m};
    final cards = <MemberCard>[];
    for (final row in rows) {
      final member = byId[row.memberId];
      final role = member?.role.toLowerCase();
      final card = _card(row, showsBusiness: true, isOwner: role == BusinessRole.owner.value);
      final always = role == BusinessRole.photographer.value && member!.isActive;
      if (always || card.hasActivity) cards.add(card);
    }
    return cards
      ..sort((a, b) {
        if (a.isUnassigned != b.isUnassigned) return a.isUnassigned ? 1 : -1;
        final byTotal = b.totalBusiness.compareTo(a.totalBusiness);
        return byTotal != 0 ? byTotal : a.name.compareTo(b.name);
      });
  }

  static MemberCard _card(MemberRow m, {required bool showsBusiness, bool isOwner = false}) => MemberCard(
        name: m.isUnassigned ? 'Unassigned' : m.name,
        initials: m.isUnassigned ? '' : _initials(m.name),
        isOwner: isOwner,
        isUnassigned: m.isUnassigned,
        done: m.appointmentsMade,
        booked: m.appointmentsBooked,
        deposit: m.depositIncome,
        appointmentBusiness: m.shootingIncome - m.commissionShooting,
        appointmentPhotographer: m.commissionShooting,
        addonsBusiness: m.addonsIncome - m.commissionAddons,
        addonsPhotographer: m.commissionAddons,
        showsBusiness: showsBusiness,
      );

  /// Own shoots are gross (the owner pays no commission to themselves). Every other assigned
  /// Member gets a slice; the unassigned shoots, which the Business keeps, only when there are any.
  static OwnerEarnings _ownerEarnings(Overview o, BusinessFigures b, Comparison? c, MemberRow? me) {
    final others = [
      for (final m in o.members)
        if (m != me && !m.isUnassigned) m,
    ];
    return OwnerEarnings(
      total: _kpi('My earnings', b.ownerTake!, c, c?.ownerTakeChange, goodWhenUp: true),
      myShooting: me == null ? 0 : me.shootingIncome + me.addonsIncome,
      members: [
        for (final m in others)
          MemberSlice(m.name, m.shootingIncome + m.addonsIncome - m.commissionShooting - m.commissionAddons),
        for (final m in o.members)
          if (m.isUnassigned && m.shootingIncome + m.addonsIncome > 0)
            MemberSlice('Unassigned', m.shootingIncome + m.addonsIncome),
      ],
      deposit: b.ownerTakeDeposit,
    );
  }

  /// The logged-in Member's row: matched by id, or the only row when there are no
  /// business figures (a photographer sees only themselves).
  static MemberRow? _myRow(Overview o, BusinessFigures? b) {
    final myMemberId = o.myMemberId;
    if (myMemberId != null) {
      for (final m in o.members) {
        if (m.memberId == myMemberId) return m;
      }
    }
    return b == null && o.members.length == 1 ? o.members.single : null;
  }

  /// Empty when it would list at most one assigned Member; the unassigned row never
  /// counts toward that and always comes last.
  static List<MemberResult> _members(List<MemberRow> rows) {
    final assigned = rows.where((m) => !m.isUnassigned).toList();
    if (assigned.length < 2) return const [];
    return [
      for (final m in assigned) _result(m),
      for (final m in rows.where((m) => m.isUnassigned)) _result(m),
    ];
  }

  /// The change is the amount gained or lost since the previous period; none without a comparison.
  static Kpi _averageValue(BusinessFigures b, Comparison? c) {
    if (c == null) return Kpi(label: 'Average appointment value', value: b.averageAppointmentValue);
    final delta = b.averageAppointmentValue - c.previousAverageAppointmentValue;
    return Kpi(
      label: 'Average appointment value',
      value: b.averageAppointmentValue,
      deltaAmount: delta,
      tone: delta == 0
          ? ChangeTone.neutral
          : delta > 0
              ? ChangeTone.good
              : ChangeTone.bad,
    );
  }

  static MemberResult _result(MemberRow m) => MemberResult(
        name: m.isUnassigned ? 'Unassigned' : m.name,
        initials: m.isUnassigned ? '' : _initials(m.name),
        income: m.income,
        appointmentsMade: m.appointmentsMade,
        commissionEarned: m.commissionEarned,
        commissionRate: m.isUnassigned ? null : m.commissionRate,
        isUnassigned: m.isUnassigned,
      );

  static String _initials(String name) => name
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();

  /// A rise is good or bad only where it means something; [goodWhenUp] false is neutral.
  static Kpi _kpi(String label, num value, Comparison? comparison, double? change, {required bool goodWhenUp}) {
    final tone = !goodWhenUp || change == null || change == 0
        ? ChangeTone.neutral
        : change > 0
            ? ChangeTone.good
            : ChangeTone.bad;
    return Kpi(
      label: label,
      value: value,
      showChange: comparison != null,
      changePercent: change,
      tone: tone,
    );
  }

  @override
  List<Object?> get props => [
        summary,
        memberCards,
        myEarnings,
        ownerEarnings,
        totalIncome,
        bookedRevenue,
        appointments,
        appointmentsBooked,
        averageAppointmentValue,
        previousFrom,
        previousTo,
        chart,
        members,
        unresolvedAddons,
        commissionsAboveBalance,
        isEmpty,
      ];
}
