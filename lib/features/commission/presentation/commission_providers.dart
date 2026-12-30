import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../addon/presentation/providers/addon_providers.dart';
import '../../business/presentation/providers/business_providers.dart';
import '../../package/presentation/providers/package_providers.dart';
import '../data/addon_commission_source.dart';
import '../data/package_commission_source.dart';
import 'commission_board_notifier.dart';

typedef CommissionBoardProvider
    = AutoDisposeStateNotifierProvider<CommissionBoardNotifier, CommissionBoardState>;

/// Member Commissions on the Packages of a Business, by business id.
final packageCommissionBoardProvider = StateNotifierProvider.autoDispose
    .family<CommissionBoardNotifier, CommissionBoardState, int>((ref, businessId) {
  return CommissionBoardNotifier(
    source: PackageCommissionSource(
      businessId: businessId,
      commissions: ref.read(memberAdminRepositoryProvider),
      packages: ref.read(packageRepositoryProvider),
    ),
  );
});

/// Add-on Commissions of a Business, by business id.
final addonCommissionBoardProvider = StateNotifierProvider.autoDispose
    .family<CommissionBoardNotifier, CommissionBoardState, int>((ref, businessId) {
  return CommissionBoardNotifier(
    source: AddonCommissionSource(
      businessId: businessId,
      addons: ref.read(addonRepositoryProvider),
    ),
  );
});
