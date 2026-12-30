import 'package:dio/dio.dart';
import 'package:photography_business_frontend/core/utils/effective_date.dart';
import '../../domain/entities/overview.dart';
import '../../domain/entities/timeframe.dart';
import '../models/overview_models.dart';


class OverviewRemoteDatasource {
  final Dio client;
  OverviewRemoteDatasource({required this.client});

  /// The dates are plain `yyyy-MM-dd` (Paris time), sent without any timezone conversion.
  Future<Overview> getOverview({
    required int businessId,
    required Timeframe timeframe,
    required OverviewBucket groupBy,
  }) async {
    final r = await client.get('/business/$businessId/overview', queryParameters: {
      'from': isoDay(timeframe.start),
      'to': isoDay(timeframe.end),
      'group_by': groupBy.name,
    });
    return overviewFromJson(r.data);
  }
}
