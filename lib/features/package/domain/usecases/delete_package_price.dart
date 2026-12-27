import 'package:dartz/dartz.dart';
import 'package:photography_business_frontend/core/error/failure.dart';
import 'package:photography_business_frontend/core/usecases/usecase.dart';
import '../repositories/package_repository.dart';
import 'package_params.dart';

class DeletePackagePrice extends Usecase<void, DeletePackagePriceParams> {
  final PackageRepository repository;

  DeletePackagePrice({required this.repository});

  @override
  Future<Either<Failure, void>> call(DeletePackagePriceParams params) {
    return repository.deletePackagePrice(params.priceId);
  }
}
