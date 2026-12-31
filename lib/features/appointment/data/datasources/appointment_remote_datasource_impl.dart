import 'package:dio/dio.dart';
import 'package:photography_business_frontend/core/utils/effective_date.dart';
import '../models/appointment_model.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/workflow/appointment_event.dart';
import 'appointment_remote_datasource.dart';

class AppointmentRemoteDatasourceImpl implements AppointmentRemoteDatasource {
  final Dio client;

  AppointmentRemoteDatasourceImpl({required this.client});

  @override
  Future<Appointment> createAppointment({
    int? memberId,
    int? businessId,
    required int packageId,
    required int packagePriceId,
    required String clientFirstName,
    required String clientLastName,
    String? clientEmail,
    String? clientPhone,
    required DateTime appointmentDate,
    DateTime? bookedOn,
    required double priceAtBooking,
    required double depositAmount,
    required double remainingAmount,
  }) async {
    final response = await client.post(
      '/appointments/',
      data: {
        if (memberId != null) 'member_id': memberId,
        if (businessId != null) 'business_id': businessId,
        'package_id': packageId,
        'package_price_id': packagePriceId,
        'client_first_name': clientFirstName,
        'client_last_name': clientLastName,
        // Required keys; null when the client gave none.
        'client_email': clientEmail,
        'client_phone': clientPhone,
        'appointment_date': appointmentDate.toIso8601String(),
        if (bookedOn != null) 'booked_on': isoDay(bookedOn),
        'price_at_booking': priceAtBooking,
        'deposit_amount': depositAmount,
        'remaining_amount': remainingAmount,
        // The server calculates the commission; the keys are still required.
        'commission_percent_at_booking': null,
        'commission_amount_at_booking': null,
      },
    );
    return AppointmentModel.fromJson(response.data);
  }

  @override
  Future<List<Appointment>> getMyAppointments({String? status}) async {
    final response = await client.get(
      '/appointments/me',
      queryParameters: {if (status != null) 'status': status},
    );
    final List<dynamic> list = response.data;
    return list.map((json) => AppointmentModel.fromJson(json)).toList();
  }

  @override
  Future<List<Appointment>> getAppointmentsForBusiness({
    required int businessId,
    String? status,
  }) async {
    final response = await client.get(
      '/appointments/business/$businessId',
      queryParameters: {if (status != null) 'status': status},
    );
    final List<dynamic> list = response.data;
    return list.map((json) => AppointmentModel.fromJson(json)).toList();
  }

  @override
  Future<Appointment> getAppointmentById({
    required int businessId,
    required int appointmentId,
  }) async {
    final response = await client.get(
      '/appointments/business/$businessId/appointments/$appointmentId',
    );
    return AppointmentModel.fromJson(response.data);
  }

  @override
  Future<Appointment> updateAppointment({
    required int businessId,
    required int appointmentId,
    String? clientFirstName,
    String? clientLastName,
    String? clientEmail,
    String? clientPhone,
    DateTime? appointmentDate,
    DateTime? bookedOn,
    String? appointmentLocation,
    String? appointmentDuration,
    String? appointmentNote,
    int? numberOfPersons,
    String? privacyOptOut,
    String? addsOns,
    int? memberId,
  }) async {
    final response = await client.patch(
      '/appointments/business/$businessId/appointments/$appointmentId',
      data: {
        if (clientFirstName != null) 'client_first_name': clientFirstName,
        if (clientLastName != null) 'client_last_name': clientLastName,
        if (clientEmail != null) 'client_email': clientEmail,
        if (clientPhone != null) 'client_phone': clientPhone,
        if (appointmentDate != null)
          'appointment_date': appointmentDate.toIso8601String(),
        if (bookedOn != null) 'booked_on': isoDay(bookedOn),
        if (appointmentLocation != null) 'appointment_location': appointmentLocation,
        if (appointmentDuration != null) 'appointment_duration': appointmentDuration,
        if (appointmentNote != null) 'appointment_note': appointmentNote,
        if (numberOfPersons != null) 'number_of_persons': numberOfPersons,
        if (privacyOptOut != null) 'privacy_opt_out': privacyOptOut,
        if (addsOns != null) 'adds_ons': addsOns,
        if (memberId != null) 'member_id': memberId,
      },
    );
    return AppointmentModel.fromJson(response.data);
  }

  @override
  Future<void> deleteAppointment(int appointmentId) async {
    await client.delete('/appointments/$appointmentId');
  }

  @override
  Future<Appointment> fireAppointmentEvent({
    required int businessId,
    required int appointmentId,
    required AppointmentEvent event,
  }) async {
    final response = await client.post(
      '/appointments/business/$businessId/appointments/$appointmentId/${event.wireName}',
    );
    return AppointmentModel.fromJson(response.data);
  }

  String _appointmentPath(int businessId, int appointmentId) =>
      '/appointments/business/$businessId/appointments/$appointmentId';

  @override
  Future<Appointment> replaceAppointmentAddons({
    required int businessId,
    required int appointmentId,
    required Map<int, int> addons,
  }) async {
    final response = await client.put(
      '${_appointmentPath(businessId, appointmentId)}/addons',
      data: [
        for (final e in addons.entries) {'addon_id': e.key, 'quantity': e.value},
      ],
    );
    return AppointmentModel.fromJson(response.data);
  }

  @override
  Future<Appointment> resolveUnresolvedAddon({
    required int businessId,
    required int appointmentId,
    required int unresolvedId,
    required int addonId,
    required int quantity,
  }) async {
    final response = await client.post(
      '${_appointmentPath(businessId, appointmentId)}/unresolved-addons/$unresolvedId/resolve',
      data: {'addon_id': addonId, 'quantity': quantity},
    );
    return AppointmentModel.fromJson(response.data);
  }
}
