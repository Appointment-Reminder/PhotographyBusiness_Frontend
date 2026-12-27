import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photography_business_frontend/features/business/domain/usecases/AdminUseCases/GetMemberCommissionUser.dart';
import 'package:photography_business_frontend/features/business/presentation/providers/business_providers.dart';

final getMemberCommissionUserProvider = Provider<GetMemberCommissionUser>((ref){
  return GetMemberCommissionUser(repository: ref.read(memberAdminRepositoryProvider));
});
