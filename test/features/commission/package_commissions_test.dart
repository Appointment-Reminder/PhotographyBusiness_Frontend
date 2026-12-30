import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:photography_business_frontend/features/commission/data/package_commission_source.dart';
import 'package:photography_business_frontend/features/commission/domain/commission_version.dart';
import 'package:photography_business_frontend/features/commission/presentation/commission_board_notifier.dart';

import 'fakes.dart';

final now = DateTime(2026, 12, 28, 12);

void main() {
  late FakeMemberAdminRepository commissions;
  late FakePackageRepository packages;
  late CommissionBoardNotifier board;

  setUp(() {
    commissions = FakeMemberAdminRepository();
    packages = FakePackageRepository();
    board = CommissionBoardNotifier(
      source: PackageCommissionSource(
          businessId: 7, commissions: commissions, packages: packages),
      now: () => now,
    );
  });

  List<int> historyIds() => [for (final v in board.state.history) v.id];
  CommissionStatus statusOf(int id) =>
      board.state.statusOf(board.state.history.firstWhere((v) => v.id == id), now);

  group('showing a Member', () {
    test('lists the Packages with their category and selects the first', () async {
      await board.showMember(5);

      expect([for (final i in board.state.items) (i.name, i.subtitle)],
          [('P1', 'Wedding'), ('P2', 'Studio')]);
      expect(board.state.itemId, 1);
    });

    test('shows the commission in effect today on each Package, whatever order '
        'the backend answers in', () async {
      commissions.commissions.addAll([
        commission(3, DateTime(2027, 2, 1), amount: 30),
        commission(2, DateTime(2026, 6, 1), amount: 20),
        commission(1, DateTime(2026, 1, 1), amount: 10),
        commission(4, DateTime(2026, 1, 1), member: 6, package: 2),
      ]);

      await board.showMember(5);

      expect(board.state.current![1]!.amount, 20);
      expect(board.state.current![2], isNull);
    });

    test('lists every version by start date and marks current and upcoming', () async {
      commissions.commissions.addAll([
        commission(3, DateTime(2027, 2, 1)),
        commission(1, DateTime(2026, 1, 1)),
        commission(4, DateTime(2027, 5, 1)),
        commission(2, DateTime(2026, 6, 1)),
        commission(9, DateTime(2026, 7, 1), package: 2),
      ]);

      await board.showMember(5);

      expect(historyIds(), [1, 2, 3, 4]);
      expect([for (final id in historyIds()) statusOf(id)], [
        CommissionStatus.past,
        CommissionStatus.current,
        CommissionStatus.upcoming,
        CommissionStatus.upcoming,
      ]);
    });

    test('selecting another Package shows its history', () async {
      commissions.commissions.addAll([
        commission(1, DateTime(2026)),
        commission(2, DateTime(2026), package: 2),
      ]);
      await board.showMember(5);

      await board.showItem(2);

      expect(historyIds(), [2]);
    });

    test('keeps the selected Package when the Member changes', () async {
      await board.showMember(5);
      await board.showItem(2);

      await board.showMember(6);

      expect(board.state.itemId, 2);
    });

    test('a failing Package listing is shown as an error', () async {
      packages.failListing = 'no access';

      await board.showMember(5);

      expect(board.state.error, 'no access');
    });

    test('a failing commission read is shown, and no Package claims "none"', () async {
      commissions.failListing = 'boom';

      await board.showMember(5);

      expect(board.state.current, isNull);
      expect(board.state.currentError, 'boom');
      expect(board.state.historyError, 'boom');
    });
  });

  test('a commission read that works again clears its error', () async {
    commissions.failListing = 'boom';
    await board.showMember(5);
    commissions.failListing = null;

    await board.showMember(5);

    expect(board.state.currentError, isNull);
  });

  group('adding a version', () {
    setUp(() async {
      commissions.commissions.add(commission(1, DateTime(2026, 6, 1), amount: 20));
      await board.showMember(5);
    });

    test('with a past start date becomes current when it is the latest started', () async {
      final error = await board.add(
          amount: '25', isPercentage: true, effectiveFrom: DateTime(2026, 9, 1));

      expect(error, isNull);
      expect(commissions.calls, ['create 5/1 25 % 2026-09-01T00:00:00.000']);
      expect(historyIds(), [1, 100]);
      expect(board.state.current![1]!.amount, 25);
    });

    test('with a future start date is upcoming and changes nothing today', () async {
      await board.add(
          amount: '25', isPercentage: false, effectiveFrom: DateTime(2027, 3, 1));

      expect(statusOf(100), CommissionStatus.upcoming);
      expect(board.state.current![1]!.amount, 20);
    });

    test('on a date that already has one is refused without calling the backend', () async {
      final error = await board.add(
          amount: '25', isPercentage: false, effectiveFrom: DateTime(2026, 6, 1));

      expect(error, contains('edit that one instead'));
      expect(commissions.calls, isEmpty);
    });

    test('rejects amounts that are not whole and positive', () async {
      for (final bad in ['', 'abc', '-1', '1.5']) {
        expect(
            await board.add(
                amount: bad, isPercentage: false, effectiveFrom: DateTime(2027)),
            isNotNull,
            reason: bad);
      }
      expect(commissions.calls, isEmpty);
    });

    test('a percentage above 100 is refused, the same number in euros is not', () async {
      expect(
          await board.add(amount: '101', isPercentage: true, effectiveFrom: DateTime(2027)),
          'Enter a whole percentage from 0 to 100');
      expect(commissions.calls, isEmpty);

      expect(
          await board.add(amount: '101', isPercentage: false, effectiveFrom: DateTime(2027)),
          isNull);
    });

    test('a backend error is returned and nothing changes', () async {
      commissions.failSave = 'refused';
      final before = board.state;

      final error = await board.add(
          amount: '25', isPercentage: false, effectiveFrom: DateTime(2027));

      expect(error, 'refused');
      expect(board.state, before);
    });
  });

  group('start dates from the Package prices', () {
    List<(int, DateTime, bool)> options() => [
          for (final o in board.state.startDates) (o.amount, o.from, o.isTaken),
        ];

    test('lists every price by start date and preselects the latest, even upcoming', () async {
      packages.prices.addAll([
        price(2, DateTime(2027, 4, 1), total: 150),
        price(1, DateTime(2026, 1, 1)),
        price(3, DateTime(2026), package: 2),
      ]);

      await board.showMember(5);

      expect(options(), [
        (100, DateTime(2026, 1, 1), false),
        (150, DateTime(2027, 4, 1), false),
      ]);
      expect(board.state.defaultStartDate!.from, DateTime(2027, 4, 1));
    });

    test('a price date that already has a version is taken and not preselected', () async {
      packages.prices.addAll(
          [price(1, DateTime(2026, 1, 1)), price(2, DateTime(2026, 12, 1))]);
      // Saved with a time of day, as the old inline editing did.
      commissions.commissions.add(commission(1, DateTime(2026, 12, 1, 15, 30)));

      await board.showMember(5);

      expect([for (final o in board.state.startDates) o.isTaken], [false, true]);
      expect(board.state.defaultStartDate!.from, DateTime(2026, 1, 1));
    });

    test('with every price date taken, a custom date is preselected', () async {
      packages.prices.add(price(1, DateTime(2026)));
      commissions.commissions.add(commission(1, DateTime(2026)));

      await board.showMember(5);

      expect(board.state.defaultStartDate, isNull);
    });

    test('with no price, a custom date is preselected', () async {
      await board.showMember(5);

      expect(board.state.startDates, isEmpty);
      expect(board.state.defaultStartDate, isNull);
    });

    test('a failing price read is reported without hiding the history', () async {
      packages.failPrices = 'no prices';
      commissions.commissions.add(commission(1, DateTime(2026)));

      await board.showMember(5);

      expect(board.state.pricesError, 'no prices');
      expect(historyIds(), [1]);
    });
  });

  test('a slow read answering after a delete does not bring the version back', () async {
    commissions.commissions.addAll([
      commission(1, DateTime(2026, 1, 1), amount: 10),
      commission(2, DateTime(2026, 6, 1), amount: 20),
    ]);
    await board.showMember(5);
    final latest = board.state.history.last;
    final hold = commissions.holdListing = Completer<void>();
    final slow = board.showItem(1);
    commissions.holdListing = null;

    await board.remove(latest);
    hold.complete();
    await slow;

    expect(historyIds(), [1]);
  });

  group('correcting a version', () {
    setUp(() async {
      commissions.commissions.addAll([
        commission(1, DateTime(2026, 1, 1), amount: 10),
        commission(2, DateTime(2026, 6, 1), amount: 20),
      ]);
      await board.showMember(5);
    });

    test('saves the amount and percentage flag in place', () async {
      final error = await board.correct(board.state.history.last,
          amount: '30', isPercentage: true);

      expect(error, isNull);
      expect(commissions.calls, ['update 2 30 %']);
      expect(historyIds(), [1, 2]);
      expect(board.state.history.last.effectiveFrom, DateTime(2026, 6, 1));
      expect(board.state.current![1]!.amount, 30);
    });

    test('rejects a bad amount without calling the backend', () async {
      expect(
          await board.correct(board.state.history.last,
              amount: 'x', isPercentage: true),
          isNotNull);
      expect(commissions.calls, isEmpty);
    });

    test('a backend error is returned and the previous values are kept', () async {
      commissions.failSave = 'refused';
      final before = board.state;

      final error = await board.correct(board.state.history.last,
          amount: '30', isPercentage: true);

      expect(error, 'refused');
      expect(board.state, before);
    });
  });

  group('deleting a version', () {
    setUp(() async {
      commissions.commissions.addAll([
        commission(1, DateTime(2026, 1, 1), amount: 10),
        commission(2, DateTime(2026, 6, 1), amount: 20),
      ]);
      await board.showMember(5);
    });

    test('brings the history, marks and Package column up to date', () async {
      final error = await board.remove(board.state.history.last);

      expect(error, isNull);
      expect(historyIds(), [1]);
      expect(statusOf(1), CommissionStatus.current);
      expect(board.state.current![1]!.amount, 10);
    });

    test('a refusal returns the backend message and keeps the version', () async {
      commissions.refuseDelete = 'An Appointment uses this commission';
      final before = board.state;

      final error = await board.remove(board.state.history.last);

      expect(error, 'An Appointment uses this commission');
      expect(board.state, before);
    });
  });
}
