import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

import 'package:photography_business_frontend/core/presentation/theme/app_colors.dart';
import 'package:photography_business_frontend/core/presentation/theme/app_text_styles.dart';
import 'package:photography_business_frontend/features/package/presentation/widgets/PackageAndPricingWidgets/molecule/category_row.dart';
import 'package:photography_business_frontend/features/package/presentation/widgets/PackageAndPricingWidgets/molecule/column_header.dart';
import 'package:photography_business_frontend/features/package/presentation/widgets/PackageAndPricingWidgets/molecule/package_row.dart';
import 'package:photography_business_frontend/features/package/presentation/widgets/PackageAndPricingWidgets/molecule/price_history_row.dart';

// ─── Data models (local to this widget, no domain dependency) ────────────────

class PriceEntry {
  final String id;
  final DateTime? effectiveFrom; // null only for dev fixtures
  final String amount;
  final String deposit;
  final String currency;
  final String from;
  final String? to;
  final bool isCurrent;

  const PriceEntry({
    this.id = '',
    this.effectiveFrom,
    required this.amount,
    this.deposit = '0',
    required this.currency,
    required this.from,
    required this.to,
    required this.isCurrent,
  });
}

class PackageEntry {
  final String id;
  final String name;
  final String description;
  final String? jotformAlias;
  final List<PriceEntry> prices;

  const PackageEntry({
    required this.id,
    required this.name,
    required this.description,
    required this.prices,
    this.jotformAlias,
  });

  String? get currentPrice {
    final current = prices.where((p) => p.isCurrent).firstOrNull;
    if (current == null) return null;
    return '${current.amount} ${current.currency}';
  }
}

class CategoryEntry {
  final String id;
  final String name;
  final List<PackageEntry> packages;

  const CategoryEntry({
    required this.id,
    required this.name,
    required this.packages,
  });
}

// ─── Widget ──────────────────────────────────────────────────────────────────

class ThreeColumnCard extends StatefulWidget {
  final List<CategoryEntry> categories;
  final double height;
  final bool isSubmitting;


  /// name
  final Future<void> Function(String name)? onAddCategory;
  /// categoryId, name, description
  final Future<void> Function(String categoryId, String name, String description)? onAddPackage;
  /// packageId, effectiveFrom (MM/YYYY), amount
  final Future<void> Function(String packageId, DateTime effectiveFrom, String amount, String deposit)? onAddPrice;

  /// packageId, priceId, effectiveFrom, amount, deposit. Returns the backend's
  /// error message (shown to the user), or null on success.
  final Future<String?> Function(String packageId, String priceId, DateTime effectiveFrom, String amount, String deposit)? onEditPrice;
  /// packageId, priceId. Same return contract as [onEditPrice].
  final Future<String?> Function(String packageId, String priceId)? onDeletePrice;

  final Future<void> Function(String packageId, String name, String description, String? jotformAlias)? onEditPackage;
  final Future<void> Function(String packageId)? onDeletePackage;

  const ThreeColumnCard({
    super.key,
    required this.categories,
    this.height = 420,
    this.isSubmitting = false,
    this.onAddCategory,
    this.onAddPackage,
    this.onAddPrice,
    this.onEditPackage,
    this.onEditPrice,
    this.onDeletePrice,
    this.onDeletePackage,
  });

  @override
  State<ThreeColumnCard> createState() => _ThreeColumnCardState();
}

class _ThreeColumnCardState extends State<ThreeColumnCard> {
  String? _selectedCategoryId;
  String? _selectedPackageId;

  bool _addingCategory = false;
  final _newCatNameCtrl = TextEditingController();

  bool _addingPackage = false;
  final _newPkgNameCtrl = TextEditingController();
  final _newPkgDescCtrl = TextEditingController();

  bool _addingPrice = false;
  DateTime? _newPriceDate;
  final _newPriceAmountCtrl = TextEditingController();
  final _newPriceDepositCtrl = TextEditingController();
  String? _priceError;
  String? _editingPriceId;
  String? _editingPricePackageId;

  String? _editingPackageId;
  late final _editNameCtrl = TextEditingController();
  late final _editDescCtrl = TextEditingController();
  late final _editJotformCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.categories.firstOrNull?.id;
    _selectedPackageId = widget.categories.firstOrNull?.packages.firstOrNull?.id;
  }

  @override
  void didUpdateWidget(covariant ThreeColumnCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep selection valid if the underlying lists changed (e.g. after a create).
    if (_selectedCategoryId == null ||
        widget.categories.none((c) => c.id == _selectedCategoryId)) {
      _selectedCategoryId = widget.categories.firstOrNull?.id;
      _selectedPackageId = _selectedCategory?.packages.firstOrNull?.id;
    } else if (_selectedPackageId == null ||
        (_selectedCategory?.packages.none((p) => p.id == _selectedPackageId) ?? true)) {
      _selectedPackageId = _selectedCategory?.packages.firstOrNull?.id;
    }
  }

  @override
  void dispose() {
    _newCatNameCtrl.dispose();
    _newPkgNameCtrl.dispose();
    _newPkgDescCtrl.dispose();
    _newPriceAmountCtrl.dispose();
    _newPriceDepositCtrl.dispose();
    super.dispose();
  }

  CategoryEntry? get _selectedCategory =>
      widget.categories.firstWhereOrNull((c) => c.id == _selectedCategoryId);

  PackageEntry? get _selectedPackage =>
      _selectedCategory?.packages.firstWhereOrNull((p) => p.id == _selectedPackageId);

  void _selectCategory(String categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
      _selectedPackageId = widget.categories
          .firstWhereOrNull((c) => c.id == categoryId)
          ?.packages
          .firstOrNull
          ?.id;
      _addingPackage = false;
      _addingPrice = false;
    });
  }

  Future<void> _submitCategory() async {
    final name = _newCatNameCtrl.text.trim();
    if (name.isEmpty || widget.onAddCategory == null) return;
    await widget.onAddCategory!(name);
    _newCatNameCtrl.clear();
    setState(() => _addingCategory = false);
  }

  Future<void> _submitPackage() async {
    final name = _newPkgNameCtrl.text.trim();
    final categoryId = _selectedCategoryId;
    if (name.isEmpty || categoryId == null || widget.onAddPackage == null) return;
    await widget.onAddPackage!(categoryId, name, _newPkgDescCtrl.text.trim());
    _newPkgNameCtrl.clear();
    _newPkgDescCtrl.clear();
    setState(() => _addingPackage = false);
  }

  // _submitPrice becomes:
  Future<void> _submitPrice() async {
    final amount = _newPriceAmountCtrl.text.trim();
    final packageId = _selectedPackageId;
    final depositText = _newPriceDepositCtrl.text.trim();
    final editingId = _editingPriceId;
    if (_newPriceDate == null || amount.isEmpty || packageId == null) return;
    if (editingId == null ? widget.onAddPrice == null : widget.onEditPrice == null) return;
    final total = int.tryParse(amount);
    final deposit = depositText.isEmpty ? 0 : int.tryParse(depositText);
    if (total == null || total <= 0 || deposit == null || deposit < 0) {
      setState(() => _priceError = 'Enter valid whole amounts');
      return;
    }
    if (deposit >= total) {
      setState(() => _priceError = 'Deposit must be less than the package price');
      return;
    }
    if (editingId != null) {
      // Corrected in place. On a backend refusal (price used by an appointment,
      // date clash) keep the form open so the user can adjust.
      final error = await widget.onEditPrice!(
          _editingPricePackageId ?? packageId, editingId, _newPriceDate!, amount, deposit.toString());
      if (!mounted) return;
      if (error != null) {
        _showError(error);
        return;
      }
    } else {
      await widget.onAddPrice!(packageId, _newPriceDate!, amount, deposit.toString());
      if (!mounted) return;
    }
    _resetPriceForm();
    setState(() => _addingPrice = false);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _resetPriceForm() {
    _newPriceDate = null;
    _newPriceAmountCtrl.clear();
    _newPriceDepositCtrl.clear();
    _priceError = null;
    _editingPriceId = null;
    _editingPricePackageId = null;
  }

  /// Editing corrects the price in place: the form is pre-filled from the row
  /// and saved with PUT. "+" still adds a new dated version.
  void _startEditPrice(PriceEntry price) {
    setState(() {
      _addingPrice = true;
      _editingPriceId = price.id;
      _editingPricePackageId = _selectedPackageId;
      _newPriceDate = price.effectiveFrom;
      _priceError = null;
      _newPriceAmountCtrl.text = price.amount;
      _newPriceDepositCtrl.text = price.deposit == '0' ? '' : price.deposit;
    });
  }

  void _startEditPackage(PackageEntry pkg) {
    setState(() {
      _editingPackageId = pkg.id;
      _editNameCtrl.text = pkg.name;
      _editDescCtrl.text = pkg.description;
      _editJotformCtrl.text = pkg.jotformAlias ?? '';
    });
  }

  Future<void> _submitEditPackage() async {
    final name = _editNameCtrl.text.trim();
    final desc = _editDescCtrl.text.trim();
    if (name.isEmpty || desc.isEmpty || _editingPackageId == null || widget.onEditPackage == null) return;
    await widget.onEditPackage!(_editingPackageId!, name, desc, _editJotformCtrl.text.trim().isEmpty ? null : _editJotformCtrl.text.trim());
    setState(() => _editingPackageId = null);
  }

  Future<void> _confirmDeletePackage(PackageEntry pkg) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete package?'),
        content: Text('"${pkg.name}" and its price history will be removed. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true && widget.onDeletePackage != null) {
      await widget.onDeletePackage!(pkg.id);
    }
  }

  Future<void> _confirmDeletePrice(PriceEntry price) async {
    final packageId = _selectedPackageId;
    if (packageId == null || widget.onDeletePrice == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete price?'),
        content: Text('The price from ${price.from} (${price.amount} ${price.currency}) will be removed. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final error = await widget.onDeletePrice!(packageId, price.id);
    if (!mounted) return;
    if (error != null) {
      _showError(error);
    } else if (_editingPriceId == price.id) {
      setState(() {
        _addingPrice = false;
        _resetPriceForm();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = _selectedCategory;
    final selectedPackage = _selectedPackage;

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: AppColors.active,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.hardEdge,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Col 1 — Categories
            SizedBox(
              width: 220,
              child: _Column(
                header: 'Category',
                onAdd: widget.onAddCategory == null ? null : () => setState(() => _addingCategory = !_addingCategory),
                itemCount: widget.categories.length,
                itemBuilder: (context, i) {
                  final cat = widget.categories[i];
                  return CategoryRow(
                    name: cat.name,
                    isSelected: cat.id == _selectedCategoryId,
                    onTap: () => _selectCategory(cat.id),
                  );
                },
                emptyLabel: widget.categories.isEmpty ? 'No categories yet' : null,
                footer: _addingCategory
                    ? _InlineCreateForm(
                  fields: [
                    _InlineField(label: 'Category name', controller: _newCatNameCtrl, autofocus: true),
                  ],
                  isSubmitting: widget.isSubmitting,
                  onSubmit: _submitCategory,
                  onCancel: () => setState(() {
                    _addingCategory = false;
                    _newCatNameCtrl.clear();
                  }),
                )
                    : null,
              ),
            ),

            const _VerticalDivider(),

            // Col 2 — Packages
            Expanded(
              child: _Column(
                header: 'Package',
                onAdd: (widget.onAddPackage == null || selectedCategory == null)
                    ? null
                    : () => setState(() => _addingPackage = !_addingPackage),
                itemCount: selectedCategory?.packages.length ?? 0,
                itemBuilder: (context, i) {
                  final pkg = selectedCategory!.packages[i];
                  return Column(
                    children: [
                      PackageRow(
                        name: pkg.name,
                        description: pkg.description,
                        currentPrice: pkg.currentPrice,
                        isSelected: pkg.id == _selectedPackageId,
                        onTap: () => setState(() {
                          _selectedPackageId = pkg.id;
                          _addingPrice = false;
                        }),
                        onEdit: widget.onEditPackage == null ? null : () => _startEditPackage(pkg),
                        onDelete: widget.onDeletePackage == null ? null : () => _confirmDeletePackage(pkg),
                      ),
                      if (_editingPackageId == pkg.id)
                        _InlineCreateForm(
                          fields: [
                            _InlineField(label: 'Name', controller: _editNameCtrl, autofocus: true),
                            _InlineField(label: 'Description', controller: _editDescCtrl),
                            _InlineField(label: 'Jotform alias', controller: _editJotformCtrl),
                          ],
                          isSubmitting: widget.isSubmitting,
                          onSubmit: _submitEditPackage,
                          onCancel: () => setState(() => _editingPackageId = null),
                        ),
                    ],
                  );
                },
                emptyLabel: (selectedCategory?.packages.isEmpty ?? true) ? 'No packages yet' : null,
                footer: _addingPackage
                    ? _InlineCreateForm(
                  fields: [
                    _InlineField(label: 'Package name', controller: _newPkgNameCtrl, autofocus: true),
                    _InlineField(label: 'Description', controller: _newPkgDescCtrl),
                  ],
                  isSubmitting: widget.isSubmitting,
                  onSubmit: _submitPackage,
                  onCancel: () => setState(() {
                    _addingPackage = false;
                    _newPkgNameCtrl.clear();
                    _newPkgDescCtrl.clear();
                  }),
                )
                    : null,
              ),
            ),

            const _VerticalDivider(),

            // Col 3 — Price history
            Expanded(
              child: _Column(
                header: 'Pricing',
                onAdd: (widget.onAddPrice == null || selectedPackage == null)
                    ? null
                    : () => setState(() {
                          // "+" always means add: leave edit mode if active.
                          final wasEditing = _editingPriceId != null;
                          if (wasEditing) _resetPriceForm();
                          _addingPrice = wasEditing ? true : !_addingPrice;
                        }),
                itemCount: selectedPackage?.prices.length ?? 0,
                itemBuilder: (context, i) {
                  final price = selectedPackage!.prices[i];
                  return PriceHistoryRow(
                    from: price.from,
                    to: price.to,
                    amount: price.amount,
                    deposit: price.deposit,
                    onEdit: widget.onEditPrice == null ? null : () => _startEditPrice(price),
                    onDelete: widget.onDeletePrice == null ? null : () => _confirmDeletePrice(price),
                    currency: price.currency,
                    isCurrent: price.isCurrent,
                  );
                },
                emptyLabel: (selectedPackage?.prices.isEmpty ?? true) ? 'No prices yet' : null,
                footer: _addingPrice
                    ? _InlineCreateForm(
                  fields: [
                    _DatePickerField(
                      label: 'Effective from',
                      value: _newPriceDate,
                      onPick: (d) => setState(() => _newPriceDate = d),
                    ),
                    _InlineField(label: 'Package price (EUR)', controller: _newPriceAmountCtrl, keyboardType: TextInputType.number),
                    _InlineField(label: 'Deposit (EUR)', controller: _newPriceDepositCtrl, keyboardType: TextInputType.number),
                    if (_priceError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(_priceError!, style: AppTextStyles.mono12.copyWith(color: Colors.red)),
                      ),
                  ],
                  submitLabel: _editingPriceId == null ? 'Add' : 'Save',
                  isSubmitting: widget.isSubmitting,
                  onSubmit: _submitPrice,
                  onCancel: () => setState(() {
                    _addingPrice = false;
                    _resetPriceForm();
                  }),
                )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Internal helpers ─────────────────────────────────────────────────────────

class _Column extends StatelessWidget {
  final String header;
  final VoidCallback? onAdd;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final String? emptyLabel;
  final Widget? footer;

  const _Column({
    required this.header,
    required this.itemCount,
    required this.itemBuilder,
    this.onAdd,
    this.emptyLabel,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColumnHeader(header, onAdd: onAdd),
        Expanded(
          child: itemCount == 0 && emptyLabel != null
              ? Center(child: Text(emptyLabel!, style: AppTextStyles.muted12))
              : ListView.builder(itemCount: itemCount, itemBuilder: itemBuilder),
        ),
        if (footer != null) footer!,
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return const VerticalDivider(width: 1, thickness: 1, color: AppColors.border);
  }
}

class _InlineCreateForm extends StatelessWidget {
  final List<Widget> fields;
  final bool isSubmitting;
  final String submitLabel;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;

  const _InlineCreateForm({
    required this.fields,
    this.submitLabel = 'Add',
    required this.isSubmitting,
    required this.onSubmit,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: AppColors.sidebarBg,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...fields,
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: isSubmitting ? null : onSubmit,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryText.withOpacity(isSubmitting ? 0.5 : 1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        isSubmitting ? 'Saving…' : submitLabel,
                        style: AppTextStyles.mono12.copyWith(color: AppColors.active, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onCancel,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.close, size: 14, color: AppColors.mutedText),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onPick;

  const _DatePickerField({required this.label, required this.value, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTextStyles.monoMuted10.copyWith(letterSpacing: 1.2)),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: value ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
            if (picked != null) onPick(picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.active,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, size: 12, color: AppColors.mutedText),
                const SizedBox(width: 8),
                Text(
                  value == null
                      ? 'Select date'
                      : '${value!.day.toString().padLeft(2, '0')}/${value!.month.toString().padLeft(2, '0')}/${value!.year}',
                  style: AppTextStyles.mono12,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _InlineField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool autofocus;
  final TextInputType keyboardType;

  const _InlineField({
    required this.label,
    required this.controller,
    this.autofocus = false,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTextStyles.monoMuted10.copyWith(letterSpacing: 1.2)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          autofocus: autofocus,
          keyboardType: keyboardType,
          style: AppTextStyles.mono12,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            filled: true,
            fillColor: AppColors.active,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: AppColors.primaryText, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}