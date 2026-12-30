import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:photography_business_frontend/core/error/failure.dart';
import 'package:photography_business_frontend/features/business/domain/entities/member_commission.dart';
import 'package:photography_business_frontend/features/business/domain/repositories/member_admin_repository.dart';
import 'package:photography_business_frontend/features/package/domain/entities/package.dart';
import 'package:photography_business_frontend/features/package/domain/entities/package_category.dart';
import 'package:photography_business_frontend/features/package/domain/entities/package_price.dart';
import 'package:photography_business_frontend/features/package/domain/repositories/package_repository.dart';

class FakeMemberAdminRepository implements MemberAdminRepository {
  final calls = <String>[];

  /// Returned in this order, which tests deliberately shuffle.
  final List<MemberCommission> commissions = [];
  String? failListing;
  String? failSave;
  int nextId = 100;

  /// When set, a listing or a save answers only once this completes, with
  /// what was true when it was asked.
  Completer<void>? holdListing;
  Completer<void>? holdSave;

  @override
  Future<Either<Failure, List<MemberCommission>>> getBusinessCommissions(
      {required int businessId}) async {
    final Either<Failure, List<MemberCommission>> answer = failListing != null
        ? Left(ServerFailure(failListing!))
        : Right([...commissions]);
    await holdListing?.future;
    return answer;
  }

  @override
  Future<Either<Failure, MemberCommission>> createMemberCommission({
    required int businessMemberId,
    required int packageId,
    required int commissionAmount,
    required bool commissionIsPercentage,
    required DateTime effectiveFrom,
  }) async {
    calls.add('create $businessMemberId/$packageId $commissionAmount '
        '${commissionIsPercentage ? '%' : 'EUR'} ${effectiveFrom.toIso8601String()}');
    await holdSave?.future;
    if (failSave != null) return Left(ServerFailure(failSave!));
    final c = commission(nextId++, effectiveFrom,
        member: businessMemberId,
        package: packageId,
        amount: commissionAmount,
        percent: commissionIsPercentage);
    commissions.add(c);
    return Right(c);
  }

  @override
  Future<Either<Failure, MemberCommission>> updateMemberCommission({
    required int id,
    required int commissionAmount,
    required bool commissionIsPercentage,
  }) async {
    calls.add('update $id $commissionAmount ${commissionIsPercentage ? '%' : 'EUR'}');
    if (failSave != null) return Left(ServerFailure(failSave!));
    final i = commissions.indexWhere((c) => c.id == id);
    final old = commissions[i];
    commissions[i] = commission(id, old.effectivefrom,
        member: old.businessMemberId,
        package: old.packageId,
        amount: commissionAmount,
        percent: commissionIsPercentage);
    return Right(commissions[i]);
  }

  String? refuseDelete;

  @override
  Future<Either<Failure, void>> deleteMemberCommission(int commissionId) async {
    calls.add('delete $commissionId');
    if (refuseDelete != null) return Left(ServerFailure(refuseDelete!));
    commissions.removeWhere((c) => c.id == commissionId);
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakePackageRepository implements PackageRepository {
  List<Package> packages = [package(1, category: 10), package(2, category: 11)];
  String? failListing;
  final List<PackagePrice> prices = [];
  String? failPrices;

  @override
  Future<Either<Failure, List<PackagePrice>>> getPackagePriceHistory(int packageId) async =>
      failPrices != null
          ? Left(ServerFailure(failPrices!))
          : Right([...prices.where((p) => p.packageId == packageId)]);

  @override
  Future<Either<Failure, List<Package>>> getPackagesForBusiness(int businessId) async =>
      failListing != null ? Left(ServerFailure(failListing!)) : Right(packages);

  @override
  Future<Either<Failure, List<PackageCategory>>> getPackageCategoriesForBusiness(
          int businessId) async =>
      const Right([
        PackageCategory(id: 10, name: 'Wedding', businessId: 7),
        PackageCategory(id: 11, name: 'Studio', businessId: 7),
      ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Package package(int id, {required int category}) => Package(
      id: id,
      businessId: 7,
      categoryId: category,
      name: 'P$id',
      description: '',
      isActive: true,
    );

PackagePrice price(int id, DateTime from, {int package = 1, int total = 100}) =>
    PackagePrice(
      id: id,
      packageId: package,
      totalPrice: total,
      depositAmount: 0,
      remainingAmount: total,
      isPersonal: false,
      effectiveFrom: from,
    );

MemberCommission commission(
  int id,
  DateTime from, {
  int member = 5,
  int package = 1,
  int amount = 10,
  bool percent = false,
}) =>
    MemberCommission(
      id: id,
      businessMemberId: member,
      packageId: package,
      commissionAmount: amount,
      commissionIsPercentage: percent,
      effectivefrom: from,
    );
