import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../core/error/failure.dart';
import 'commission_version.dart';

/// A Package or Add-on a Business Member can earn a commission on.
class CommissionItem extends Equatable {
  final int id;
  final String name;
  final String? subtitle;

  const CommissionItem({required this.id, required this.name, this.subtitle});

  @override
  List<Object?> get props => [id, name, subtitle];
}

/// A price of a Package or Add-on: the amount and the day it applies from.
class ItemPrice extends Equatable {
  final int amount;
  final DateTime effectiveFrom;

  const ItemPrice({required this.amount, required this.effectiveFrom});

  @override
  List<Object?> get props => [amount, effectiveFrom];
}

/// Where the commissions of one side (Packages or Add-ons) of one Business are
/// read and written.
abstract class CommissionSource {
  Future<Either<Failure, List<CommissionItem>>> items();

  /// The Member's commission in effect at [now], by item id.
  Future<Either<Failure, Map<int, CommissionVersion>>> currentFor(int memberId, DateTime now);

  /// Every version, in any order.
  Future<Either<Failure, List<CommissionVersion>>> history({
    required int memberId,
    required int itemId,
  });

  /// Every price of the item, in any order.
  Future<Either<Failure, List<ItemPrice>>> prices(int itemId);

  Future<Either<Failure, void>> create({
    required int memberId,
    required int itemId,
    required int amount,
    required bool isPercentage,
    required DateTime effectiveFrom,
  });

  /// Corrects the version [id] in place; its start date does not change.
  Future<Either<Failure, void>> correct({
    required int id,
    required int amount,
    required bool isPercentage,
  });

  Future<Either<Failure, void>> delete(int id);
}
