import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photography_business_frontend/features/business/presentation/providers/business_providers.dart';
import 'package:photography_business_frontend/features/commission/presentation/commission_providers.dart';
import 'package:photography_business_frontend/features/commission/presentation/widgets/commission_columns.dart';
import 'package:photography_business_frontend/features/package/presentation/providers/package_providers.dart';

import 'fakes.dart';

void main() {
  late FakeMemberAdminRepository commissions;
  late FakePackageRepository packages;

  setUp(() {
    commissions = FakeMemberAdminRepository()
      ..commissions.add(commission(1, DateTime(2026, 1, 1), amount: 20));
    packages = FakePackageRepository()
      ..prices.add(price(1, DateTime(2026, 5, 1)));
  });

  Future<void> show(WidgetTester tester, {bool canManage = true}) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        memberAdminRepositoryProvider.overrideWithValue(commissions),
        packageRepositoryProvider.overrideWithValue(packages),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 640,
              height: 480,
              child: CommissionColumns(
                provider: packageCommissionBoardProvider(7),
                memberId: 5,
                itemLabel: 'Package',
                noneLabel: 'none',
                canManage: canManage,
                header: const SizedBox(width: 160),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('adds a version from a Package price', (tester) async {
    await show(tester);
    expect(find.text('20 EUR'), findsNWidgets(2));
    expect(find.text('none'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('100 EUR · from 01/05/2026'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '25');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('from 01/05/2026'), findsOneWidget);
    expect(find.text('25 EUR'), findsNWidgets(2));
  });

  testWidgets('offers no add, edit or delete to a Member who cannot manage', (tester) async {
    await show(tester, canManage: false);

    expect(find.text('from 01/01/2026'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsNothing);
    expect(find.byTooltip('Edit'), findsNothing);
    expect(find.byTooltip('Delete'), findsNothing);
  });

  testWidgets('the add form survives the prices disappearing while it is open', (tester) async {
    await show(tester);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    packages.failPrices = 'no prices';

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Custom date'), findsOneWidget);
  });

  testWidgets('a refusal arriving after the form was closed is still shown', (tester) async {
    commissions.failSave = 'refused';
    final hold = commissions.holdSave = Completer<void>();
    await show(tester);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '25');
    await tester.tap(find.text('Add'));
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    hold.complete();
    await tester.pumpAndSettle();

    expect(find.text('refused'), findsOneWidget);
  });

  testWidgets('corrects a version, the start date staying as it is', (tester) async {
    await show(tester);

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Custom date'), findsNothing);
    await tester.enterText(find.byType(TextField), '30');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('30 EUR'), findsNWidgets(2));
  });

  testWidgets('shows why a delete is refused and keeps the version', (tester) async {
    commissions.refuseDelete = 'An Appointment uses this commission';
    await show(tester);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('An Appointment uses this commission'), findsOneWidget);
    expect(find.text('from 01/01/2026'), findsOneWidget);
  });
}
