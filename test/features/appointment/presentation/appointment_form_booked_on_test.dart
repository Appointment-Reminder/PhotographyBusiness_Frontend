import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:photography_business_frontend/core/error/failure.dart';
import 'package:photography_business_frontend/core/utils/effective_date.dart';
import 'package:photography_business_frontend/features/appointment/domain/entities/appointment.dart';
import 'package:photography_business_frontend/features/appointment/domain/repositories/appointment_repository.dart';
import 'package:photography_business_frontend/features/appointment/presentation/providers/appointment_addon_providers.dart';
import 'package:photography_business_frontend/features/appointment/presentation/providers/appointment_providers.dart';
import 'package:photography_business_frontend/features/appointment/presentation/widgets/appointment_form_sheet.dart';
import 'package:photography_business_frontend/features/business/domain/entities/business_member.dart';
import 'package:photography_business_frontend/features/business/domain/repositories/business_member_repository.dart';
import 'package:photography_business_frontend/features/business/presentation/providers/member_providers.dart';
import 'package:photography_business_frontend/features/package/domain/entities/package.dart';
import 'package:photography_business_frontend/features/package/domain/entities/package_category.dart';
import 'package:photography_business_frontend/features/package/domain/entities/package_price.dart';
import 'package:photography_business_frontend/features/package/domain/repositories/package_repository.dart';
import 'package:photography_business_frontend/features/package/presentation/providers/package_providers.dart';

class _Appointments implements AppointmentRepository {
  DateTime? patchedBookedOn;
  int patches = 0;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #updateAppointment) {
      patches++;
      patchedBookedOn = invocation.namedArguments[#bookedOn] as DateTime?;
      return Future<Either<Failure, Appointment>>.value(Right(_existing));
    }
    return super.noSuchMethod(invocation);
  }
}

class _Members implements BusinessMemberRepository {
  @override
  getBusinessMembers(int businessId) async => const Right<Failure, List<BusinessMember>>([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PackagePrice _price(int id, int packageId, int total, DateTime from) => PackagePrice(
      id: id,
      packageId: packageId,
      totalPrice: total,
      depositAmount: total ~/ 10,
      remainingAmount: total - total ~/ 10,
      isPersonal: false,
      effectiveFrom: from,
    );

Package _package(int id) => Package(
    id: id, businessId: 7, categoryId: 1, name: 'P$id', description: '', isActive: true);

class _Packages implements PackageRepository {
  @override
  getPackageCategoriesForBusiness(int businessId) async =>
      const Right<Failure, List<PackageCategory>>([]);

  @override
  getPackagesForBusiness(int businessId) async =>
      Right<Failure, List<Package>>([_package(1), _package(2)]);

  @override
  getPackagePriceHistory(int packageId) async => Right<Failure, List<PackagePrice>>([
        _price(packageId * 10 + 1, packageId, packageId * 100, DateTime(2020, 1, 1)),
        // In effect from the 1st of this month.
        _price(packageId * 10 + 2, packageId, packageId * 100 + 50,
            DateTime(parisToday(DateTime.now()).year, parisToday(DateTime.now()).month, 1)),
      ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _existing = Appointment(
  id: 3,
  businessId: 7,
  formId: null,
  clientFirstName: 'Ann',
  clientLastName: 'Lee',
  appointmentDate: DateTime(2026, 5, 1, 10),
  appointmentDuration: 60,
  bookedOn: DateTime(2026, 3, 4),
  status: 'pending',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  late _Appointments appointments;

  Future<void> open(WidgetTester tester, {Appointment? existing, bool manager = true}) async {
    appointments = _Appointments();
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appointmentRepositoryProvider.overrideWithValue(appointments),
        packageRepositoryProvider.overrideWithValue(_Packages()),
        businessMemberRepositoryProvider.overrideWithValue(_Members()),
        isBusinessManagerProvider.overrideWith((ref, id) => manager),
      ],
      child: MaterialApp(home: Scaffold(body: AppointmentFormSheet(businessId: 7, existing: existing))),
    ));
    await tester.pumpAndSettle();
  }

  String text(WidgetTester tester, String label) =>
      tester.widget<TextField>(find.widgetWithText(TextField, label)).controller!.text;

  Future<void> pickPackage(WidgetTester tester, String name) async {
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  /// Picks 15 January of the previous year in the Booked on date picker.
  Future<void> backdate(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(InputDecorator, 'Booked on'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    final year = parisToday(DateTime.now()).year - 1;
    await tester.enterText(find.descendant(of: find.byType(Dialog), matching: find.byType(TextField)), '01/15/$year');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  testWidgets('a new Appointment is booked today', (tester) async {
    await open(tester);
    expect(find.text(DateFormat('d MMM yyyy').format(parisToday(DateTime.now()))), findsOneWidget);
  });

  testWidgets('the amounts follow the Package and the booked-on date', (tester) async {
    await open(tester);
    await pickPackage(tester, 'P1');
    expect(text(tester, 'Price at booking'), '150');

    await pickPackage(tester, 'P2');
    expect(text(tester, 'Price at booking'), '250');

    await backdate(tester);
    expect(text(tester, 'Price at booking'), '200');
    expect(text(tester, 'Deposit'), '20');
    expect(text(tester, 'Remaining'), '180');
  });

  testWidgets('amounts the user typed stay', (tester) async {
    await open(tester);
    await pickPackage(tester, 'P1');
    await tester.enterText(find.widgetWithText(TextField, 'Deposit'), '42');

    await pickPackage(tester, 'P2');
    await backdate(tester);

    expect(text(tester, 'Deposit'), '42');
    expect(text(tester, 'Price at booking'), '200');
  });

  testWidgets('saving an unchanged booked-on date does not send it', (tester) async {
    await open(tester, existing: _existing);
    expect(find.text('4 Mar 2026'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(appointments.patches, 1);
    expect(appointments.patchedBookedOn, isNull);
  });

  testWidgets('saving a corrected booked-on date sends it', (tester) async {
    await open(tester, existing: _existing);
    await backdate(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(appointments.patchedBookedOn, DateTime(parisToday(DateTime.now()).year - 1, 1, 15));
  });

  testWidgets('a photographer does not see the field when editing', (tester) async {
    await open(tester, existing: _existing, manager: false);
    expect(find.text('Booked on'), findsNothing);
  });
}
