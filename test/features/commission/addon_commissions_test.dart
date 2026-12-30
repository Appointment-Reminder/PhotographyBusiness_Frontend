import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photography_business_frontend/core/error/failure.dart';
import 'package:photography_business_frontend/features/addon/domain/entities/addon.dart';
import 'package:photography_business_frontend/features/addon/domain/entities/addon_commission.dart';
import 'package:photography_business_frontend/features/addon/domain/entities/addon_price.dart';
import 'package:photography_business_frontend/features/addon/domain/repositories/addon_repository.dart';
import 'package:photography_business_frontend/features/commission/data/addon_commission_source.dart';
import 'package:photography_business_frontend/features/commission/domain/commission_version.dart';
import 'package:photography_business_frontend/features/commission/presentation/commission_board_notifier.dart';

final now = DateTime(2026, 12, 28, 12);

class FakeAddonRepository implements AddonRepository {
  final calls = <String>[];
  List<Addon> addons = [addon(1), addon(2, active: false), addon(3)];
  final List<AddonCommission> versions = [];
  final List<AddonPrice> prices = [];
  String? failHistory;
  int nextId = 100;

  @override
  Future<Either<Failure, List<Addon>>> getAddons(int businessId) async => Right(addons);

  /// As the backend does: every active Add-on, a flat 0 with no id where the
  /// Member has none.
  @override
  Future<Either<Failure, List<AddonCommission>>> listMemberAddonCommissions({
    required int businessId,
    required int memberId,
  }) async =>
      Right([
        for (final a in addons.where((a) => a.isActive))
          (versions
                  .where((v) =>
                      v.addonId == a.id &&
                      v.businessMemberId == memberId &&
                      !v.effectiveFrom.isAfter(now))
                  .toList()
                ..sort((x, y) => y.effectiveFrom.compareTo(x.effectiveFrom)))
              .firstOrNull ??
              commission(null, DateTime(2020), addonId: a.id, amount: 0),
      ]);

  @override
  Future<Either<Failure, List<AddonCommission>>> getAddonCommissionHistory({
    required int addonId,
    required int memberId,
  }) async =>
      failHistory != null
          ? Left(ServerFailure(failHistory!))
          : Right([
              ...versions
                  .where((v) => v.addonId == addonId && v.businessMemberId == memberId),
            ]);

  @override
  Future<Either<Failure, List<AddonPrice>>> getAddonPriceHistory(int addonId) async =>
      Right([...prices.where((p) => p.addonId == addonId)]);

  @override
  Future<Either<Failure, AddonCommission>> createAddonCommission({
    required int memberId,
    required int addonId,
    required int commissionAmount,
    required bool commissionIsPercentage,
    required DateTime effectiveFrom,
  }) async {
    calls.add('create $memberId/$addonId $commissionAmount');
    final c = commission(nextId++, effectiveFrom,
        addonId: addonId, amount: commissionAmount);
    versions.add(c);
    return Right(c);
  }

  @override
  Future<Either<Failure, AddonCommission>> updateAddonCommission({
    required int id,
    required int commissionAmount,
    required bool commissionIsPercentage,
  }) async {
    calls.add('update $id $commissionAmount');
    final i = versions.indexWhere((v) => v.id == id);
    versions[i] = commission(id, versions[i].effectiveFrom,
        addonId: versions[i].addonId, amount: commissionAmount);
    return Right(versions[i]);
  }

  @override
  Future<Either<Failure, void>> deleteAddonCommission(int commissionId) async {
    calls.add('delete $commissionId');
    versions.removeWhere((v) => v.id == commissionId);
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Addon addon(int id, {bool active = true}) => Addon(
      id: id,
      businessId: 7,
      name: 'A$id',
      jotformAlias: 'a$id',
      isActive: active,
      hasDuration: false,
      hasQuantity: false,
    );

AddonCommission commission(int? id, DateTime from, {int addonId = 1, int amount = 10}) =>
    AddonCommission(
      id: id,
      businessMemberId: 5,
      addonId: addonId,
      commissionAmount: amount,
      commissionIsPercentage: false,
      effectiveFrom: from,
    );

void main() {
  late FakeAddonRepository repo;
  late CommissionBoardNotifier board;

  setUp(() {
    repo = FakeAddonRepository();
    board = CommissionBoardNotifier(
      source: AddonCommissionSource(businessId: 7, addons: repo),
      now: () => now,
    );
  });

  test('lists the active Add-ons; one with no commission has none in effect', () async {
    repo.versions.add(commission(4, DateTime(2026), addonId: 3, amount: 20));

    await board.showMember(5);

    expect([for (final i in board.state.items) i.name], ['A1', 'A3']);
    expect(board.state.current!.keys, [3]);
    expect(board.state.current![3]!.amount, 20);
  });

  test('shows the history of the selected Add-on, with its prices as start dates', () async {
    repo.versions.addAll([
      commission(2, DateTime(2027, 3, 1)),
      commission(1, DateTime(2026, 1, 1)),
    ]);
    repo.prices.add(
        AddonPrice(id: 1, addonId: 1, price: 40, effectiveFrom: DateTime(2026, 5, 1)));

    await board.showMember(5);

    expect([for (final v in board.state.history) v.id], [1, 2]);
    expect(board.state.statusOf(board.state.history.last, now), CommissionStatus.upcoming);
    expect(board.state.defaultStartDate!.amount, 40);
  });

  test('creates, corrects and deletes a version', () async {
    await board.showMember(5);

    await board.add(amount: '15', isPercentage: false, effectiveFrom: DateTime(2026, 2, 1));
    expect(board.state.current![1]!.amount, 15);

    await board.correct(board.state.history.single, amount: '18', isPercentage: false);
    expect(board.state.current![1]!.amount, 18);

    await board.remove(board.state.history.single);
    expect(board.state.history, isEmpty);
    expect(board.state.current![1], isNull);
    expect(repo.calls, ['create 5/1 15', 'update 100 18', 'delete 100']);
  });

  test('a failing history leaves the Add-on column as it is', () async {
    repo.versions.add(commission(1, DateTime(2026), amount: 20));
    repo.failHistory = 'Not found';

    await board.showMember(5);

    expect(board.state.historyError, 'Not found');
    expect(board.state.history, isEmpty);
    expect(board.state.current![1]!.amount, 20);
    expect(board.state.error, isNull);
    expect(board.state.currentError, isNull);
  });
}
