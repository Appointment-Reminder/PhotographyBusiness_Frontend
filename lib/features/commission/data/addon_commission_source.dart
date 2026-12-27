import 'package:dartz/dartz.dart';
import '../../../core/error/failure.dart';
import '../../addon/domain/entities/addon_commission.dart';
import '../../addon/domain/repositories/addon_repository.dart';
import '../domain/commission_source.dart';
import '../domain/commission_version.dart';

/// Add-on Commissions. Only active Add-ons are offered.
class AddonCommissionSource implements CommissionSource {
  final int businessId;
  final AddonRepository addons;

  AddonCommissionSource({required this.businessId, required this.addons});

  @override
  Future<Either<Failure, List<CommissionItem>>> items() async {
    final listed = await addons.getAddons(businessId);
    return listed.map((all) => [
          for (final a in all)
            if (a.isActive) CommissionItem(id: a.id, name: a.name),
        ]);
  }

  /// The backend picks the version in effect, so [now] is not needed.
  @override
  Future<Either<Failure, Map<int, CommissionVersion>>> currentFor(
      int memberId, DateTime now) async {
    final listed = await addons.listMemberAddonCommissions(
        businessId: businessId, memberId: memberId);
    // The flat 0 the backend fills in has no id: there is no version behind it.
    return listed.map((all) => {
          for (final c in all)
            if (c.id != null) c.addonId: _version(c),
        });
  }

  @override
  Future<Either<Failure, List<CommissionVersion>>> history({
    required int memberId,
    required int itemId,
  }) async {
    final listed =
        await addons.getAddonCommissionHistory(addonId: itemId, memberId: memberId);
    return listed.map((all) => all.map(_version).toList());
  }

  @override
  Future<Either<Failure, List<ItemPrice>>> prices(int itemId) async {
    final listed = await addons.getAddonPriceHistory(itemId);
    return listed.map((all) => [
          for (final p in all) ItemPrice(amount: p.price, effectiveFrom: p.effectiveFrom),
        ]);
  }

  @override
  Future<Either<Failure, void>> create({
    required int memberId,
    required int itemId,
    required int amount,
    required bool isPercentage,
    required DateTime effectiveFrom,
  }) =>
      addons.createAddonCommission(
        memberId: memberId,
        addonId: itemId,
        commissionAmount: amount,
        commissionIsPercentage: isPercentage,
        effectiveFrom: effectiveFrom,
      );

  @override
  Future<Either<Failure, void>> correct({
    required int id,
    required int amount,
    required bool isPercentage,
  }) =>
      addons.updateAddonCommission(
        id: id,
        commissionAmount: amount,
        commissionIsPercentage: isPercentage,
      );

  @override
  Future<Either<Failure, void>> delete(int id) => addons.deleteAddonCommission(id);

  CommissionVersion _version(AddonCommission c) => CommissionVersion(
        id: c.id!,
        amount: c.commissionAmount,
        isPercentage: c.commissionIsPercentage,
        effectiveFrom: c.effectiveFrom,
      );
}
