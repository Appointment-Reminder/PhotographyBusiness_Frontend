import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart';
import '../../../core/error/failure.dart';
import '../../business/domain/entities/member_commission.dart';
import '../../business/domain/repositories/member_admin_repository.dart';
import '../../package/domain/repositories/package_repository.dart';
import '../domain/commission_source.dart';
import '../domain/commission_version.dart';

/// Member Commissions on Packages. The backend lists them for the whole
/// Business, so history and current are both derived from that one list.
class PackageCommissionSource implements CommissionSource {
  final int businessId;
  final MemberAdminRepository commissions;
  final PackageRepository packages;

  PackageCommissionSource({
    required this.businessId,
    required this.commissions,
    required this.packages,
  });

  @override
  Future<Either<Failure, List<CommissionItem>>> items() async {
    final listed = await packages.getPackagesForBusiness(businessId);
    final categories = await packages.getPackageCategoriesForBusiness(businessId);
    return listed.flatMap((all) => categories.map((cats) {
          final names = {for (final c in cats) c.id: c.name};
          return [
            for (final p in all)
              CommissionItem(id: p.id, name: p.name, subtitle: names[p.categoryId]),
          ];
        }));
  }

  @override
  Future<Either<Failure, Map<int, CommissionVersion>>> currentFor(
      int memberId, DateTime now) async {
    final listed = await _ofMember(memberId);
    return listed.map((all) {
      final byPackage = groupBy(all, (MemberCommission c) => c.packageId);
      return {
        for (final entry in byPackage.entries)
          if (CommissionVersion.currentOf(entry.value.map(_version), now) case final current?)
            entry.key: current,
      };
    });
  }

  @override
  Future<Either<Failure, List<CommissionVersion>>> history({
    required int memberId,
    required int itemId,
  }) async {
    final listed = await _ofMember(memberId);
    return listed.map((all) => [
          for (final c in all)
            if (c.packageId == itemId) _version(c),
        ]);
  }

  @override
  Future<Either<Failure, List<ItemPrice>>> prices(int itemId) async {
    final listed = await packages.getPackagePriceHistory(itemId);
    return listed.map((all) => [
          for (final p in all)
            ItemPrice(amount: p.totalPrice, effectiveFrom: p.effectiveFrom),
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
      commissions.createMemberCommission(
        businessMemberId: memberId,
        packageId: itemId,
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
      commissions.updateMemberCommission(
        id: id,
        commissionAmount: amount,
        commissionIsPercentage: isPercentage,
      );

  @override
  Future<Either<Failure, void>> delete(int id) => commissions.deleteMemberCommission(id);

  Future<Either<Failure, List<MemberCommission>>> _ofMember(int memberId) async {
    final listed = await commissions.getBusinessCommissions(businessId: businessId);
    return listed.map((all) => all.where((c) => c.businessMemberId == memberId).toList());
  }

  CommissionVersion _version(MemberCommission c) => CommissionVersion(
        id: c.id,
        amount: c.commissionAmount,
        isPercentage: c.commissionIsPercentage,
        effectiveFrom: c.effectivefrom,
      );
}
