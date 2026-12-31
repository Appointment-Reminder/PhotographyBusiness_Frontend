import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photography_business_frontend/core/network/dio_provider.dart';
import 'package:photography_business_frontend/features/business/presentation/providers/business_providers.dart';
import 'package:photography_business_frontend/features/business/presentation/providers/member_providers.dart';
import '../../data/datasources/overview_remote_datasource.dart';
import '../../data/repositories/overview_repository_impl.dart';
import '../../domain/entities/overview.dart';
import '../../domain/entities/timeframe.dart';
import '../../domain/repositories/overview_repository.dart';
import 'state/dashboard_view_state.dart';

final overviewRepositoryProvider = Provider<OverviewRepository>((ref) {
  return OverviewRepositoryImpl(
    remote: OverviewRemoteDatasource(client: ref.read(dioProvider)),
    networkInfo: ref.read(networkInfoProvider),
  );
});

/// Today, overridable in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class TimeframeNotifier extends StateNotifier<Timeframe> {
  final DateTime Function() _now;

  TimeframeNotifier(this._now)
      : super(Timeframe.preset(TimeframePreset.thisMonth, today: _now()));

  void selectPreset(TimeframePreset preset) =>
      state = Timeframe.preset(preset, today: _now());

  void selectCustom(DateTime start, DateTime end) => state = Timeframe.custom(start, end);
}

/// The Dashboard Timeframe: kept while the Selected Business changes, held in
/// memory only so it is back on This month after a restart.
final timeframeProvider = StateNotifierProvider<TimeframeNotifier, Timeframe>(
    (ref) => TimeframeNotifier(ref.read(clockProvider)));

/// A bucket the user picked on the chart toggle, valid only for the Timeframe it was
/// picked on; any other Timeframe goes back to its automatic bucket.
class BucketChoice {
  final Timeframe timeframe;
  final OverviewBucket bucket;
  const BucketChoice(this.timeframe, this.bucket);
}

class BucketChoiceNotifier extends StateNotifier<BucketChoice?> {
  final Ref _ref;
  BucketChoiceNotifier(this._ref) : super(null);

  void select(OverviewBucket bucket) =>
      state = BucketChoice(_ref.read(timeframeProvider), bucket);
}

final bucketChoiceProvider =
    StateNotifierProvider<BucketChoiceNotifier, BucketChoice?>((ref) => BucketChoiceNotifier(ref));

/// The bucket the chart groups by: the user's choice for this Timeframe, else the automatic one.
final bucketProvider = Provider<OverviewBucket>((ref) {
  final timeframe = ref.watch(timeframeProvider);
  final choice = ref.watch(bucketChoiceProvider);
  return choice != null && choice.timeframe == timeframe ? choice.bucket : timeframe.bucket;
});

class DashboardLoadException implements Exception {
  final String message;
  DashboardLoadException(this.message);

  @override
  String toString() => message;
}

/// The raw overview of the Selected Business over the Timeframe. Changing either
/// refetches; while it does, the previous value stays on the AsyncValue.
/// Retry with `ref.invalidate(overviewProvider)`.
final overviewProvider = FutureProvider.autoDispose<Overview>((ref) async {
  final businessId = ref.watch(selectedBusinessProvider.select((b) => b?.id));
  final timeframe = ref.watch(timeframeProvider);
  final bucket = ref.watch(bucketProvider);
  if (businessId == null) throw DashboardLoadException('No business selected');

  final result = await ref.read(overviewRepositoryProvider).getOverview(
        businessId: businessId,
        timeframe: timeframe,
        groupBy: bucket,
      );
  return result.fold((f) => throw DashboardLoadException(f.message), (o) => o);
});

/// What the Dashboard renders. The overview rows carry no Business Role, so the
/// cards also need the Team.
final dashboardProvider = FutureProvider.autoDispose<DashboardViewState>((ref) async {
  final businessId = ref.watch(selectedBusinessProvider.select((b) => b?.id));
  final team = businessId == null ? null : ref.watch(businessMembersProvider(businessId));
  final overview = await ref.watch(overviewProvider.future);

  // A photographer's own card needs no roles.
  if (overview.business != null && team != null && team.members.isEmpty) {
    // Still loading: this provider is rebuilt when the Team arrives.
    if (team.isLoading) return Completer<DashboardViewState>().future;
    if (team.error != null) throw DashboardLoadException(team.error!);
  }
  return DashboardViewState.fromOverview(overview, team: team?.members ?? const []);
});
