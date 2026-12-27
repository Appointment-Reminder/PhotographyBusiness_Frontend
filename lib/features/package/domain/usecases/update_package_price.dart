import 'package:dartz/dartz.dart';
import 'package:photography_business_frontend/core/error/failure.dart';
import 'package:photography_business_frontend/core/usecases/usecase.dart';
import '../entities/package_price.dart';
import '../repositories/package_repository.dart';
import 'package_params.dart';

class UpdatePackagePrice extends Usecase<PackagePrice, UpdatePackagePriceParams> {
  final PackageRepository repository;

  UpdatePackagePrice({required this.repository});

  @override
  Future<Either<Failure, PackagePrice>> call(UpdatePackagePriceParams params) {
    return repository.updatePackagePrice(
      priceId: params.priceId,
      totalPrice: params.totalPrice,
      depositAmount: params.depositAmount,
      remainingAmount: params.remainingAmount,
      effectiveFrom: params.effectiveFrom,
    );
  }
}
