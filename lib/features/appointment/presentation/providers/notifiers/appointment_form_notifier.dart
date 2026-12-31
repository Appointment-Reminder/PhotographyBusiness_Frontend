import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/usecases/create_appointment.dart';
import '../../../domain/usecases/update_appointment.dart';
import '../../../domain/usecases/appointment_params.dart';
import '../state/appointment_form_state.dart';

class AppointmentFormNotifier extends StateNotifier<AppointmentFormState> {
  final CreateAppointmentUser createAppointment;
  final UpdateAppointment updateAppointment;

  AppointmentFormNotifier({
    required this.createAppointment,
    required this.updateAppointment,
  }) : super(const AppointmentFormState());

  /// Creates the appointment, then PATCHes in what AppointmentCreate does not
  /// accept. True once the appointment exists, even if that PATCH failed; the
  /// state then carries the error.
  Future<bool> create(CreateAppointmentParams params) async {
    state = state.copyWith(isSubmitting: true, error: null);
    final result = await createAppointment(params);

    final created = result.fold((f) {
      state = state.copyWith(isSubmitting: false, error: f.message);
      return null;
    }, (a) => a);
    if (created == null) return false;

    if (params.appointmentLocation == null &&
        params.appointmentDuration == null &&
        params.appointmentNote == null &&
        params.numberOfPersons == null) {
      state = state.copyWith(isSubmitting: false, saved: created);
      return true;
    }

    final patched = await updateAppointment(UpdateAppointmentParams(
      businessId: created.businessId,
      appointmentId: created.id,
      appointmentLocation: params.appointmentLocation,
      appointmentDuration: params.appointmentDuration,
      appointmentNote: params.appointmentNote,
      numberOfPersons: params.numberOfPersons,
    ));
    patched.fold(
      (f) => state = state.copyWith(
        isSubmitting: false,
        saved: created,
        error: 'Appointment created, but location, duration, persons and notes '
            'were not saved: ${f.message}',
      ),
      (a) => state = state.copyWith(isSubmitting: false, saved: a),
    );
    return true;
  }

  Future<bool> update({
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
    state = state.copyWith(isSubmitting: true, error: null);
    final result = await updateAppointment(UpdateAppointmentParams(
      businessId: businessId,
      appointmentId: appointmentId,
      clientFirstName: clientFirstName,
      clientLastName: clientLastName,
      clientEmail: clientEmail,
      clientPhone: clientPhone,
      appointmentDate: appointmentDate,
      bookedOn: bookedOn,
      appointmentLocation: appointmentLocation,
      appointmentDuration: appointmentDuration,
      appointmentNote: appointmentNote,
      numberOfPersons: numberOfPersons,
      privacyOptOut: privacyOptOut,
      addsOns: addsOns,
      memberId: memberId,
    ));
    return result.fold((f) {
      state = state.copyWith(isSubmitting: false, error: f.message);
      return false;
    }, (a) {
      state = state.copyWith(isSubmitting: false, saved: a);
      return true;
    });
  }

  void reset() => state = const AppointmentFormState();
}
