import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path/path.dart' as p;
import 'package:open_filex/open_filex.dart';
import '../data/cashflow_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../services/attachment_service.dart';
import '../theme/neo_theme.dart';
import '../utils/app_events.dart';
import '../utils/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/neo_button.dart';
import '../widgets/neo_input.dart';
import '../widgets/neo_dropdown.dart';
import '../widgets/neo_toast.dart';
import '../widgets/neo_fab.dart';
import '../widgets/neo_dialog.dart';
import 'category_management_screen.dart';

class TransactionFormScreen extends StatefulWidget {
  final TransactionRecord? editing;
  const TransactionFormScreen({super.key, this.editing});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = CashFlowRepository();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _type = 'EXPENSE';
  Category? _category;
  DateTime _date = DateTime.now();
  List<Category> _categories = [];
  bool _saving = false;

  // Saran judul dari transaksi yang pernah dibuat
  Timer? _titleDebounce;
  List<String> _titleSuggestions = [];
  bool _showTitleSuggestions = false;

  List<String> _existingAttachments = [];
  final List<String> _newTempAttachments = [];
  final List<String> _deletedAttachments = [];

  bool get _isEditing => widget.editing != null;

  /// Cek apakah form memiliki perubahan yang belum disimpan
  bool _hasUnsavedChanges() {
    // _isEditing pasti defined karena ada getter di class
    if (!_isEditing) {
      // Untuk transaksi baru: jika user mengetik sesuatu, itu dianggap perubahan
      final titleChanged = _titleCtrl.text.trim().isNotEmpty;
      final amountChanged = _amountCtrl.text.isNotEmpty;
      return titleChanged || amountChanged;
    }

    // Untuk edit transaksi: bandingkan dengan data awal
    // _isEditing memastikan widget.editing tidak null
    final e = widget.editing!;
    final titleChanged = _titleCtrl.text.trim() != e.title;
    final amountCtrlFormatted = formatCurrencyShort(e.amount);
    final amountChanged = _amountCtrl.text != amountCtrlFormatted;
    final noteChanged = _noteCtrl.text.trim() != (e.note ?? '');
    final typeChanged = _type != e.type;
    final dateChanged = _date != e.date;
    final attachmentsChanged = _existingAttachments.length != e.attachments.length ||
        _newTempAttachments.isNotEmpty ||
        _deletedAttachments.isNotEmpty;

    return titleChanged || amountChanged || noteChanged ||
        typeChanged || dateChanged || attachmentsChanged;
  }

  // Simpan status untuk mencegah loop saat dialog ditutup
  bool _dialogIsShowing = false;

  /// Handler ketika user menekan tombol back/arrow back
  Future<void> _handleBackPressed() async {
    if (_saving || _dialogIsShowing) return;

    // Jika edit transaksi dan tidak ada perubahan, tutup langsung
    if (_isEditing && !_hasUnsavedChanges()) {
      Navigator.pop(context);
      return;
    }

    _dialogIsShowing = true;
    // Dapatkan lokalisasi sebelum async gap
    final l10n = AppLocalizations.of(context)!;

    // Tampilkan dialog konfirmasi 3 opsi
    final result = await showNeoDialog<String>(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NeoDialogTitle(
            _isEditing && _hasUnsavedChanges()
                ? l10n.translate('edit_transaction')
                : l10n.translate('new_transaction'),
          ),
          const SizedBox(height: 16),
          Text(
            _isEditing && _hasUnsavedChanges()
                ? l10n.translate('unsaved_changes_warning')
                : l10n.translate('discard_transaction_warning'),
            style: NeoText.body(13, color: Neo.ink(context)),
          ),
          const SizedBox(height: 24),
          NeoDialogActions(
            children: [
              NeoButton(
                label: l10n.translate('save'),
                onPressed: () => Navigator.pop(context, 'save'),
                variant: NeoButtonVariant.primary,
              ),
              NeoButton(
                label: l10n.translate('close_without_saving'),
                onPressed: () => Navigator.pop(context, 'close'),
                variant: NeoButtonVariant.secondary,
              ),
              NeoButton(
                label: l10n.translate('cancel'),
                onPressed: () => Navigator.pop(context, null),
                variant: NeoButtonVariant.danger,
              ),
            ],
          ),
        ],
      ),
    );

    _dialogIsShowing = false;
    if (!mounted) return;

    // Handle result dari dialog
    if (result == 'save') {
      if (_formKey.currentState!.validate() && _category != null) {
        await _save();
      }
      // _save() sudah handle pop screen, jangan pop lagi di sini
    } else if (result == 'close') {
      Navigator.pop(context); // Tutup layar tanpa menyimpan
    }
    // null / cancel: biarkan layar tetap terbuka
  }

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final e = widget.editing!;
      _titleCtrl.text = e.title;
      _amountCtrl.text = formatCurrencyShort(e.amount);
      _noteCtrl.text = e.note ?? '';
      _type = e.type;
      _date = e.date;
      _existingAttachments = List.from(e.attachments);
    }
    // Isi kategori langsung dari cache agar frame pertama sudah lengkap dan
    // tidak ada setState tambahan di tengah animasi buka.
    _applyCategories(_repo.cachedCategories(type: _type));
    _loadCategories();
  }

  void _applyCategories(List<Category> list) {
    _categories = list;
    if (list.isEmpty) {
      _category = null;
      return;
    }
    final preferredName = _category?.name ?? widget.editing?.categoryName;
    _category = preferredName == null
        ? list.first
        : list.firstWhere(
            (c) => c.name == preferredName,
            orElse: () => list.first,
          );
  }

  bool _sameCategories(List<Category> a, List<Category> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id || a[i].name != b[i].name || a[i].type != b[i].type) {
        return false;
      }
    }
    return true;
  }

  @override
  void dispose() {
    _titleDebounce?.cancel();
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  int? get _walletIdForSuggestions =>
      _isEditing ? widget.editing!.walletId : AppState.activeWalletId;

  void _onTitleChanged(String value) {
    final query = value.trim();
    _titleDebounce?.cancel();
    if (query.isEmpty) {
      setState(() {
        _titleSuggestions = [];
        _showTitleSuggestions = false;
      });
      return;
    }

    _titleDebounce = Timer(const Duration(milliseconds: 300), () async {
      final walletId = _walletIdForSuggestions;
      if (walletId == null) return;
      try {
        final list = await _repo.getUsedTitles(walletId: walletId, query: query);
        if (!mounted) return;
        final current = _titleCtrl.text.trim().toLowerCase();
        final filtered = list
            .where((t) => t.trim().toLowerCase() != current)
            .toList();
        setState(() {
          _titleSuggestions = filtered;
          _showTitleSuggestions = filtered.isNotEmpty;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _titleSuggestions = [];
          _showTitleSuggestions = false;
        });
      }
    });
  }

  void _pickTitle(String title) {
    _titleDebounce?.cancel();
    _titleCtrl.text = title;
    _titleCtrl.selection = TextSelection.collapsed(offset: title.length);
    setState(() {
      _titleSuggestions = [];
      _showTitleSuggestions = false;
    });
  }

  Future<void> _loadCategories() async {
    final requestedType = _type;
    final list = await _repo.getCategories(type: requestedType);
    if (!mounted || requestedType != _type) return;
    if (_sameCategories(list, _categories)) {
      if (_category == null && list.isNotEmpty) {
        setState(() => _applyCategories(list));
      }
      return;
    }
    setState(() {
      _categories = list;
      _category = null;
      _applyCategories(list);
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickAttachment() async {
    try {
      final res = await AttachmentService.pick();
      if (res == null) return;
      setState(() {
        _newTempAttachments.add(res.path);
      });
    } catch (e) {
      if (!mounted) return;
      NeoToast.show(context, 'Gagal: $e');
    }
  }

  void _removeExisting(String path) {
    setState(() {
      _existingAttachments.remove(path);
      _deletedAttachments.add(path);
    });
  }

  void _removeNewTemp(String path) {
    setState(() {
      _newTempAttachments.remove(path);
    });
  }

  Future<void> _viewFile(String path, {bool isTemp = false}) async {
    try {
      if (isTemp) {
        final result = await OpenFilex.open(path);
        if (result.type != ResultType.done) throw Exception(result.message);
      } else {
        await AttachmentService.open(path);
      }
    } catch (e) {
      if (!mounted) return;
      NeoToast.show(context, 'Gagal buka: $e');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _category == null) return;
    setState(() {
      _saving = true;
      _showTitleSuggestions = false;
      _titleSuggestions = [];
    });
    try {
      for (final oldFile in _deletedAttachments) {
        await AttachmentService.delete(oldFile);
      }

      final finalAttachments = List<String>.from(_existingAttachments);
      for (final tempPath in _newTempAttachments) {
        final newFilename = await AttachmentService.copyToPermanent(tempPath);
        finalAttachments.add(newFilename);
      }

      final amount = double.parse(
        _amountCtrl.text.replaceAll('.', '').replaceAll(',', '.'));
      final t = TransactionRecord(
        id: widget.editing?.id,
        walletId: widget.editing?.walletId ?? AppState.activeWalletId,
        title: _titleCtrl.text.trim(),
        amount: amount,
        type: _type,
        categoryId: _category!.id,
        categoryName: _category!.name,
        dateMillis: _date.millisecondsSinceEpoch,
        note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        attachments: finalAttachments,
      );

      if (_isEditing) {
        await _repo.updateTransaction(t);
      } else {
        await _repo.insertTransaction(t);
      }

      AppEvents.notify();
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      NeoToast.show(context, 'Gagal simpan: $e');
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final id = widget.editing?.id;
    if (id == null) return;
    final ok = await showNeoDialog<bool>(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NeoDialogTitle(l10n.translate('delete_confirm')),
          Text(
            '"${widget.editing!.title}" ${l10n.translate('delete_msg')}',
            style: NeoText.body(13, color: Neo.ink(context)),
          ),
          NeoDialogActions(
            children: [
              NeoButton(
                label: l10n.translate('cancel'),
                variant: NeoButtonVariant.secondary,
                onPressed: () => Navigator.pop(context, false),
              ),
              NeoButton(
                label: l10n.translate('delete'),
                variant: NeoButtonVariant.danger,
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _saving = true);
    try {
      await _repo.deleteTransaction(id);
      for (final file in widget.editing!.attachments) {
        await AttachmentService.delete(file);
      }
      AppEvents.notify();
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      NeoToast.show(context, 'Gagal hapus: $e');
    }
  }

  // ── TYPE TOGGLE (Neo) ─────────────────────────────────
  Widget _buildTypeToggle() {
    final isIncome = _type == 'INCOME';

    return Row(
      children: [
        Expanded(
          child: NeoButton(
            label: l10nIncomeLabel(),
            icon: LucideIcons.arrowDownLeft,
            expanded: true,
            variant: isIncome
                ? NeoButtonVariant.income
                : NeoButtonVariant.secondary,
            onPressed: _saving
                ? null
                : () {
                    setState(() {
                      _type = 'INCOME';
                      _category = null;
                      _applyCategories(_repo.cachedCategories(type: _type));
                    });
                    _loadCategories();
                  },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: NeoButton(
            label: l10nExpenseLabel(),
            icon: LucideIcons.arrowUpRight,
            expanded: true,
            variant: !isIncome
                ? NeoButtonVariant.expense
                : NeoButtonVariant.secondary,
            onPressed: _saving
                ? null
                : () {
                    setState(() {
                      _type = 'EXPENSE';
                      _category = null;
                      _applyCategories(_repo.cachedCategories(type: _type));
                    });
                    _loadCategories();
                  },
          ),
        ),
      ],
    );
  }

  String l10nIncomeLabel() =>
      AppLocalizations.of(context)!.translate('income').toUpperCase();
  String l10nExpenseLabel() =>
      AppLocalizations.of(context)!.translate('expense').toUpperCase();

  // ── CATEGORY DROPDOWN (Neo) ───────────────────────────
  Widget _buildCategoryField() {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end, // Agar tombol sejajar bawah dengan input
      children: [
        Expanded(
          child: NeoDropdown<Category>(
            label: l10n.translate('category'), // Label otomatis di sini
            value: _category,
            items: _categories
                .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                .toList(),
            onChanged: _saving ? null : (c) => setState(() => _category = c),
          ),
        ),
        const SizedBox(width: 10),
        // Tombol Pengaturan Kategori
        Padding(
          padding: const EdgeInsets.only(bottom: 2), // Sedikit adjust
          child: NeoFab(
            icon: LucideIcons.slidersHorizontal,
            color: NeoColors.primary,
            onTap: _saving
                ? () {}
                : () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoryManagementScreen()));
                    _loadCategories();
                  },
          ),
        ),
      ],
    );
  }

  // ── DATE FIELD (Neo) ──────────────────────────────────
  Widget _buildDateField() {
    final ink = Neo.ink(context);
    return GestureDetector(
      onTap: _saving ? null : _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: Neo.paper(context),
          borderRadius: BorderRadius.circular(NeoRadius.reg),
          border: NeoBorders.reg(ink),
          boxShadow: NeoShadows.sm(ink),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(LucideIcons.calendarDays, size: 18, color: ink),
                const SizedBox(width: 10),
                Text(formatDate(_date),
                    style: NeoText.body(14, weight: FontWeight.w600, color: ink)),
              ],
            ),
            Icon(LucideIcons.pencil, size: 16,
                color: ink.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }

  // ── ATTACHMENT SECTION (Neo) ──────────────────────────
  Widget _buildAttachmentSection() {
    final ink = Neo.ink(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(l10n.translate('attachment').toUpperCase(),
              style: NeoText.label(10, color: ink)),
        ),

        ..._existingAttachments.map((path) => _buildAttachmentRow(
              ink: ink,
              label: l10n.translate('saved_attachment'),
              subtitle: null,
              iconBg: NeoColors.accent,
              icon: LucideIcons.paperclip,
              onView: () => _viewFile(path),
              onRemove: () => _removeExisting(path),
            )),

        ..._newTempAttachments.map((path) => _buildAttachmentRow(
              ink: ink,
              label: p.basename(path),
              subtitle: l10n.translate('unsaved_attachment'),
              iconBg: NeoColors.primary,
              icon: LucideIcons.cloudUpload,
              onView: () => _viewFile(path, isTemp: true),
              onRemove: () => _removeNewTemp(path),
            )),

        const SizedBox(height: 6),
        NeoButton(
          label: l10n.translate('add_attachment'),
          icon: LucideIcons.plus,
          variant: NeoButtonVariant.ghost,
          expanded: true,
          onPressed: _saving ? null : _pickAttachment,
        ),
      ],
    );
  }

  Widget _buildAttachmentRow({
    required Color ink,
    required String label,
    required String? subtitle,
    required Color iconBg,
    required IconData icon,
    required VoidCallback onView,
    required VoidCallback onRemove,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Neo.paper(context),
          borderRadius: BorderRadius.circular(NeoRadius.reg),
          border: NeoBorders.reg(ink),
          boxShadow: NeoShadows.sm(ink),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconBg,
                border: NeoBorders.thin(ink),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 16, color: NeoColors.inkLight),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: NeoText.body(12, weight: FontWeight.w700, color: ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: NeoText.label(9,
                            color: ink.withValues(alpha: 0.6))),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: Icon(LucideIcons.eye, size: 18,
                  color: ink.withValues(alpha: 0.7)),
              onPressed: onView,
            ),
            IconButton(
              icon: Icon(LucideIcons.x, size: 18,
                  color: ink.withValues(alpha: 0.7)),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ink = Neo.ink(context);
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || _dialogIsShowing) return;
        _handleBackPressed();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(LucideIcons.arrowLeft, color: ink),
            onPressed: _handleBackPressed,
          ),
          title: Text(
            _isEditing
                ? l10n.translate('edit_transaction')
                : l10n.translate('new_transaction'),
            style: NeoText.display(18, color: ink),
          ),
          actions: [
            if (_isEditing)
              IconButton(
                tooltip: l10n.translate('delete'),
                icon: const Icon(LucideIcons.trash2, color: NeoColors.neutral),
                onPressed: _saving ? null : _delete,
              ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            children: [
              _buildTypeToggle(),
              const SizedBox(height: 24),

                NeoInput(
                  controller: _titleCtrl,
                  label: l10n.translate('title'),
                  hint: l10n.translate('title_hint'),
                  prefixIcon: LucideIcons.type,
                  onChanged: _onTitleChanged,
                  onTapOutside: () => setState(() {
                    _titleSuggestions = [];
                    _showTitleSuggestions = false;
                  }),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
              if (_showTitleSuggestions && _titleSuggestions.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: Neo.paper(context),
                    border: NeoBorders.reg(ink),
                    borderRadius: BorderRadius.circular(NeoRadius.reg),
                    boxShadow: NeoShadows.md(ink),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: _titleSuggestions
                        .map(
                          (t) => ListTile(
                            dense: true,
                            visualDensity: VisualDensity.compact,
                            title: Text(
                              t,
                              style: NeoText.body(14, color: ink),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => _pickTitle(t),
                          ),
                        )
                        .toList(),
                  ),
                ),
              const SizedBox(height: 16),

              NeoInput(
                controller: _amountCtrl,
                label: l10n.translate('amount'),
                hint: '0',
                prefixIcon: LucideIcons.banknote,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  CurrencyInputFormatter(),
                ],
                textStyle: NeoText.display(24, color: ink),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Wajib diisi';
                  final n = double.tryParse(
                      v.replaceAll('.', '').replaceAll(',', '.'));
                  if (n == null || n <= 0) return 'Tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              _buildCategoryField(),
              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 6),
                child: Text(l10n.translate('date').toUpperCase(),
                    style: NeoText.label(10, color: ink)),
              ),
              _buildDateField(),
              const SizedBox(height: 16),

              NeoInput(
                controller: _noteCtrl,
                label: l10n.translate('note'),
                hint: l10n.translate('note_hint'),
                prefixIcon: LucideIcons.alignLeft,
                minLines: 2,                          // ✅ minimal 2 baris saat kosong
                maxLines: null,                       // ✅ unlimited → auto-grow ke bawah
                keyboardType: TextInputType.multiline, // ✅ Enter = newline, bukan "Selesai"
              ),
              const SizedBox(height: 24),

              _buildAttachmentSection(),
              const SizedBox(height: 40),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Neo.paper(context),
            border: Border(top: BorderSide(color: ink, width: 4)),
          ),
          child: SafeArea(
            child: NeoButton(
              label: _isEditing
                  ? l10n.translate('update')
                  : l10n.translate('save'),
              expanded: true,
              loading: _saving,
              icon: _isEditing ? LucideIcons.checkCheck : LucideIcons.check,
              variant: _type == 'INCOME'
                  ? NeoButtonVariant.income
                  : NeoButtonVariant.expense,
              onPressed: _saving ? null : _save,
            ),
          ),
        ),
      ),
    );
  }
}