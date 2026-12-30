import 'package:equatable/equatable.dart';

enum CommissionStatus { past, current, upcoming }

/// One dated Member Commission or Add-on Commission.
class CommissionVersion extends Equatable {
  final int id;
  final int amount;
  final bool isPercentage;
  final DateTime effectiveFrom;

  const CommissionVersion({
    required this.id,
    required this.amount,
    required this.isPercentage,
    required this.effectiveFrom,
  });

  static List<CommissionVersion> oldestFirst(Iterable<CommissionVersion> versions) =>
      [...versions]..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));

  /// The version in effect at [now]: the latest one that has started.
  static CommissionVersion? currentOf(Iterable<CommissionVersion> versions, DateTime now) =>
      oldestFirst(versions).where((v) => !v.effectiveFrom.isAfter(now)).lastOrNull;

  @override
  List<Object?> get props => [id, amount, isPercentage, effectiveFrom];
}
