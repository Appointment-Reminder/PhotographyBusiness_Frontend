import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/commission_source.dart';
import '../domain/commission_version.dart';

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// A price's start date, offered as the start date of a new version.
class StartDateOption extends Equatable {
  final int amount;
  final DateTime from;

  /// A version already starts that day.
  final bool isTaken;

  const StartDateOption({required this.amount, required this.from, required this.isTaken});

  @override
  List<Object?> get props => [amount, from, isTaken];
}

class CommissionBoardState extends Equatable {
  final int? memberId;
  final int? itemId;
  final List<CommissionItem> items;

  /// The Member's commission in effect, by item id. Null while unknown, so an
  /// unread commission is never shown as "none".
  final Map<int, CommissionVersion>? current;

  /// Versions of the selected item for the selected Member, oldest first.
  final List<CommissionVersion> history;

  /// Prices of the selected item, oldest first.
  final List<ItemPrice> prices;
  final String? pricesError;
  final bool loadingItems;
  final bool loadingHistory;

  /// Why the items could not be listed.
  final String? error;
  final String? currentError;
  final String? historyError;

  const CommissionBoardState({
    this.memberId,
    this.itemId,
    this.items = const [],
    this.current,
    this.history = const [],
    this.prices = const [],
    this.pricesError,
    this.loadingItems = false,
    this.loadingHistory = false,
    this.error,
    this.currentError,
    this.historyError,
  });

  CommissionStatus statusOf(CommissionVersion version, DateTime now) {
    if (version.effectiveFrom.isAfter(now)) return CommissionStatus.upcoming;
    return version == CommissionVersion.currentOf(history, now)
        ? CommissionStatus.current
        : CommissionStatus.past;
  }

  /// The version starting on the same day as [date], if any.
  CommissionVersion? versionOn(DateTime date) => history.firstWhereOrNull((v) =>
      v.effectiveFrom.year == date.year &&
      v.effectiveFrom.month == date.month &&
      v.effectiveFrom.day == date.day);

  List<StartDateOption> get startDates => [
        for (final p in prices)
          StartDateOption(
            amount: p.amount,
            from: p.effectiveFrom,
            isTaken: versionOn(p.effectiveFrom) != null,
          ),
      ];

  /// The latest price date still free; null means a custom date.
  StartDateOption? get defaultStartDate =>
      startDates.where((o) => !o.isTaken).lastOrNull;

  CommissionBoardState copyWith({
    int? memberId,
    int? Function()? itemId,
    List<CommissionItem>? items,
    Map<int, CommissionVersion>? Function()? current,
    List<CommissionVersion>? history,
    List<ItemPrice>? prices,
    String? Function()? pricesError,
    bool? loadingItems,
    bool? loadingHistory,
    String? Function()? error,
    String? Function()? currentError,
    String? Function()? historyError,
  }) =>
      CommissionBoardState(
        memberId: memberId ?? this.memberId,
        itemId: itemId != null ? itemId() : this.itemId,
        items: items ?? this.items,
        current: current != null ? current() : this.current,
        history: history ?? this.history,
        prices: prices ?? this.prices,
        pricesError: pricesError != null ? pricesError() : this.pricesError,
        loadingItems: loadingItems ?? this.loadingItems,
        loadingHistory: loadingHistory ?? this.loadingHistory,
        error: error != null ? error() : this.error,
        currentError: currentError != null ? currentError() : this.currentError,
        historyError: historyError != null ? historyError() : this.historyError,
      );

  @override
  List<Object?> get props => [
        memberId,
        itemId,
        items,
        current,
        history,
        prices,
        pricesError,
        loadingItems,
        loadingHistory,
        error,
        currentError,
        historyError,
      ];
}

/// The item and history columns of the Team page, for one side of one Business.
/// Writes return null on success, or the message to show; on failure the state
/// is left as it was.
class CommissionBoardNotifier extends StateNotifier<CommissionBoardState> {
  final CommissionSource source;
  final DateTime Function() now;

  /// Number of the latest read of each column; an older answer is dropped.
  int _currentRead = 0;
  int _historyRead = 0;

  CommissionBoardNotifier({required this.source, this.now = DateTime.now})
      : super(const CommissionBoardState());

  Future<void> showMember(int memberId) async {
    state = state.copyWith(
      memberId: memberId,
      current: () => null,
      history: const [],
      prices: const [],
      pricesError: () => null,
      loadingItems: true,
      loadingHistory: true,
      error: () => null,
      currentError: () => null,
      historyError: () => null,
    );
    final listed = await source.items();
    if (!mounted || state.memberId != memberId) return;
    final items = listed.getOrElse(() => const []);
    state = state.copyWith(
      items: items,
      itemId: () => items.any((i) => i.id == state.itemId) ? state.itemId : items.firstOrNull?.id,
      error: () => listed.fold((f) => f.message, (_) => null),
    );
    await Future.wait([_loadCurrent(), _loadHistory()]);
    if (!mounted || state.memberId != memberId) return;
    state = state.copyWith(loadingItems: false);
  }

  Future<void> showItem(int itemId) async {
    state = state.copyWith(
      itemId: () => itemId,
      history: const [],
      prices: const [],
      pricesError: () => null,
      loadingHistory: true,
      historyError: () => null,
    );
    await _loadHistory();
  }

  Future<String?> add({
    required String amount,
    required bool isPercentage,
    required DateTime effectiveFrom,
  }) async {
    final memberId = state.memberId;
    final itemId = state.itemId;
    if (memberId == null || itemId == null) return 'Nothing is selected';
    final value = _parseAmount(amount, isPercentage);
    if (value == null) return _badAmount(isPercentage);
    if (state.versionOn(effectiveFrom) != null) {
      return 'A commission already starts on ${formatDate(effectiveFrom)}: edit that one instead';
    }
    final result = await source.create(
      memberId: memberId,
      itemId: itemId,
      amount: value,
      isPercentage: isPercentage,
      effectiveFrom: effectiveFrom,
    );
    return _afterWrite(result.fold((f) => f.message, (_) => null));
  }

  Future<String?> correct(
    CommissionVersion version, {
    required String amount,
    required bool isPercentage,
  }) async {
    final value = _parseAmount(amount, isPercentage);
    if (value == null) return _badAmount(isPercentage);
    final result =
        await source.correct(id: version.id, amount: value, isPercentage: isPercentage);
    return _afterWrite(result.fold((f) => f.message, (_) => null));
  }

  Future<String?> remove(CommissionVersion version) async {
    final result = await source.delete(version.id);
    return _afterWrite(result.fold((f) => f.message, (_) => null));
  }

  String _badAmount(bool isPercentage) => isPercentage
      ? 'Enter a whole percentage from 0 to 100'
      : 'Enter a whole number, 0 or more';

  int? _parseAmount(String text, bool isPercentage) {
    final value = int.tryParse(text.trim());
    if (value == null || value < 0 || (isPercentage && value > 100)) return null;
    return value;
  }

  /// Reads both columns again after a successful write.
  Future<String?> _afterWrite(String? error) async {
    if (error == null && mounted) await Future.wait([_loadCurrent(), _loadHistory()]);
    return error;
  }

  Future<void> _loadCurrent() async {
    final memberId = state.memberId!;
    final read = ++_currentRead;
    final result = await source.currentFor(memberId, now());
    if (!mounted || read != _currentRead) return;
    result.fold(
      (f) => state = state.copyWith(current: () => null, currentError: () => f.message),
      (current) =>
          state = state.copyWith(current: () => current, currentError: () => null),
    );
  }

  /// Reads the selected item's versions and prices.
  Future<void> _loadHistory() async {
    final memberId = state.memberId;
    final itemId = state.itemId;
    final read = ++_historyRead;
    if (memberId == null || itemId == null) {
      state = state.copyWith(history: const [], prices: const [], loadingHistory: false);
      return;
    }
    final (result, priced) = await (
      source.history(memberId: memberId, itemId: itemId),
      source.prices(itemId),
    ).wait;
    // Another selection or a write has asked again since.
    if (!mounted || read != _historyRead) return;
    state = state.copyWith(
      history: CommissionVersion.oldestFirst(result.getOrElse(() => const [])),
      prices: [...priced.getOrElse(() => const [])]
        ..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom)),
      historyError: () => result.fold((f) => f.message, (_) => null),
      pricesError: () => priced.fold((f) => f.message, (_) => null),
      loadingHistory: false,
    );
  }
}
