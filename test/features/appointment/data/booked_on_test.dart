import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photography_business_frontend/features/appointment/data/datasources/appointment_remote_datasource_impl.dart';

/// Records each request body and answers with one Appointment.
class _Adapter implements HttpClientAdapter {
  final bodies = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    bodies.add(Map<String, dynamic>.from(options.data));
    return ResponseBody.fromString(
      jsonEncode({
        'id': 1,
        'business_id': 7,
        'client_first_name': 'A',
        'client_last_name': 'B',
        'appointment_date': '2026-12-01T10:00:00',
        'booked_on': '2026-11-12',
        'status': 'pending',
        'created_at': '2026-11-20T00:00:00',
        'updated_at': '2026-11-20T00:00:00',
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Adapter adapter;
  late AppointmentRemoteDatasourceImpl datasource;

  setUp(() {
    adapter = _Adapter();
    datasource = AppointmentRemoteDatasourceImpl(client: Dio()..httpClientAdapter = adapter);
  });

  Future<void> create({DateTime? bookedOn}) => datasource.createAppointment(
        packageId: 1,
        packagePriceId: 2,
        clientFirstName: 'A',
        clientLastName: 'B',
        appointmentDate: DateTime(2026, 12, 1, 10),
        bookedOn: bookedOn,
        priceAtBooking: 100,
        depositAmount: 30,
        remainingAmount: 70,
      );

  test('create sends the client phone and email, null when not given', () async {
    await create();
    expect(adapter.bodies.single, containsPair('client_phone', null));
    expect(adapter.bodies.single, containsPair('client_email', null));
  });

  test('booked_on is sent as the date alone', () async {
    await create(bookedOn: DateTime(2026, 11, 12));
    expect(adapter.bodies.single['booked_on'], '2026-11-12');
  });

  test('booked_on is left out of create and update when not given', () async {
    await create();
    await datasource.updateAppointment(businessId: 7, appointmentId: 1, clientFirstName: 'A');
    expect(adapter.bodies.any((b) => b.containsKey('booked_on')), isFalse);
  });

  test('update sends a new booked_on, and the answer carries it', () async {
    final updated = await datasource.updateAppointment(businessId: 7, appointmentId: 1, bookedOn: DateTime(2026, 11, 12));
    expect(adapter.bodies.single, {'booked_on': '2026-11-12'});
    expect(updated.bookedOn, DateTime(2026, 11, 12));
  });
}
