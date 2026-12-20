import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../data/cashflow_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/category.dart';
import '../theme/neo_theme.dart';
import '../utils/app_events.dart';
import '../widgets/neo_button.dart';
import '../widgets/neo_dialog.dart';
import '../widgets/neo_fab.dart';
import '../widgets/neo_input.dart';
import '../widgets/neo_skeleton.dart';

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});
  @override
  State<CategoryManagementScreen> createState() =>
      _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  final _repo = CashFlowRepository();

  List<Category> _categories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final categories = await _repo.getCategories();
    if (!mounted) return;
    setState(() {
      _categories = categories;
      _loading = false;
    });
  }

  Future<void> _showFormDialog({Category? existing}) async {
    final l10n = AppLocalizations.of(context)!;
    final ctrl = TextEditingController(text: existing?.name ?? '');
    var selectedType = existing?.type ?? 'EXPENSE';

    final result = await showNeoDialog<({String name, String type})>(
      context: context,
      child: StatefulBuilder(
        builder: (ctx, setDialogState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NeoDialogTitle(existing == null
                  ? l10n.translate('add_category')
                  : l10n.translate('edit_category')),
              NeoInput(
                controller: ctrl,
                label: l10n.translate('category_name'),
              ),
              const SizedBox(height: 16),
              _buildTypeSelector(
                ctx,
                l10n,
                selectedType,
                (type) => setDialogState(() => selectedType = type),
              ),
              NeoDialogActions(
                children: [
                  NeoButton(
                    label: l10n.translate('cancel'),
                    variant: NeoButtonVariant.secondary,
                    onPressed: () => Navigator.pop(ctx),
                  ),
                  NeoButton(
                    label: l10n.translate('save'),
                    onPressed: () => Navigator.pop(
                      ctx,
                      (
                        name: ctrl.text.trim(),
                        type: selectedType,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    if (result == null || result.name.isEmpty) return;

    final isIncome = result.type == 'INCOME';
    final typeChanged = existing != null && existing.type != result.type;
    final iconName = existing == null || typeChanged
        ? (isIncome ? 'salary' : 'food')
        : existing.iconName;
    final colorHex = existing == null || typeChanged
        ? (isIncome ? '#10B981' : '#EF4444')
        : existing.colorHex;

    if (existing == null) {
      await _repo.insertCategory(Category(
        name: result.name,
        type: result.type,
        iconName: iconName,
        colorHex: colorHex,
      ));
    } else {
      await _repo.updateCategory(Category(
        id: existing.id,
        name: result.name,
        type: result.type,
        iconName: iconName,
        colorHex: colorHex,
      ));
    }
    _load();
    AppEvents.notify();
  }

  Future<void> _deleteCategory(Category c) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showNeoDialog<bool>(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NeoDialogTitle(l10n.translate('delete_category_confirm')),
          Text(
            '${l10n.translate('category')} "${c.name}" ${l10n.translate('delete_category_msg')}',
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

    await _repo.deleteCategory(c.id!);
    _load();
    AppEvents.notify();
  }

  Color _onColor(Color color) =>
      ThemeData.estimateBrightnessForColor(color) == Brightness.dark
          ? Colors.white
          : NeoColors.inkLight;

  Widget _buildTypeSelector(
    BuildContext context,
    AppLocalizations l10n,
    String selectedType,
    ValueChanged<String> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            l10n.translate('category_type').toUpperCase(),
            style: NeoText.label(10, color: Neo.ink(context)),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _buildTypeOption(
                context,
                selected: selectedType == 'INCOME',
                icon: LucideIcons.arrowDownLeft,
                color: NeoColors.accent,
                label: l10n.translate('income'),
                onTap: () => onChanged('INCOME'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildTypeOption(
                context,
                selected: selectedType == 'EXPENSE',
                icon: LucideIcons.arrowUpRight,
                color: NeoColors.secondary,
                label: l10n.translate('expense'),
                onTap: () => onChanged('EXPENSE'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTypeOption(
    BuildContext context, {
    required bool selected,
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    final ink = Neo.ink(context);
    final fg = selected ? _onColor(color) : ink.withValues(alpha: 0.65);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color : Neo.paper(context),
          borderRadius: BorderRadius.circular(NeoRadius.reg),
          border: NeoBorders.reg(
            selected ? ink : ink.withValues(alpha: 0.35),
          ),
          boxShadow: selected ? NeoShadows.sm(ink) : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 6),
              Text(
                label.toUpperCase(),
                maxLines: 1,
                style: NeoText.label(10, color: fg),
              ),
              if (selected) ...[
                const SizedBox(width: 5),
                Icon(LucideIcons.check, size: 14, color: fg),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    int count,
    Color color,
    Color ink,
  ) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: NeoBorders.thin(ink),
          ),
        ),
        const SizedBox(width: 8),
        Text(title.toUpperCase(), style: NeoText.label(11, color: ink)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: ink, width: 2),
          ),
          child: Text(
            '$count',
            style: NeoText.label(9, color: _onColor(color)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 2,
            color: ink.withValues(alpha: 0.2),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTile(Category c, Color ink, AppLocalizations l10n) {
    final isIncome = c.type == 'INCOME';
    final color = isIncome ? NeoColors.accent : NeoColors.secondary;
    final typeLabel = l10n
        .translate(isIncome ? 'income' : 'expense')
        .toUpperCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Neo.paper(context),
        borderRadius: BorderRadius.circular(NeoRadius.reg),
        border: NeoBorders.reg(ink),
        boxShadow: NeoShadows.sm(ink),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              border: NeoBorders.thin(ink),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isIncome
                  ? LucideIcons.arrowDownLeft
                  : LucideIcons.arrowUpRight,
              size: 20,
              color: _onColor(color),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NeoText.body(14, weight: FontWeight.w700, color: ink),
                ),
                const SizedBox(height: 2),
                Text(
                  typeLabel,
                  style: NeoText.label(9, color: ink.withValues(alpha: 0.55)),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(LucideIcons.pencil,
                size: 18, color: ink.withValues(alpha: 0.7)),
            onPressed: () => _showFormDialog(existing: c),
          ),
          IconButton(
            icon: const Icon(LucideIcons.trash2,
                size: 18, color: NeoColors.neutral),
            onPressed: () => _deleteCategory(c),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(Color ink, AppLocalizations l10n) {
    if (_loading) {
      return Center(child: const NeoSkeletonList(count: 10));
    }

    if (_categories.isEmpty) {
      return Center(
        child: Text(
          l10n.translate('no_categories'),
          style: NeoText.body(13, color: ink.withValues(alpha: 0.5)),
        ),
      );
    }

    final income = _categories.where((c) => c.type == 'INCOME').toList();
    final expense = _categories.where((c) => c.type != 'INCOME').toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        if (income.isNotEmpty) ...[
          _buildSectionHeader(
            l10n.translate('income'),
            income.length,
            NeoColors.accent,
            ink,
          ),
          const SizedBox(height: 12),
          for (final c in income)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildCategoryTile(c, ink, l10n),
            ),
        ],
        if (income.isNotEmpty && expense.isNotEmpty) const SizedBox(height: 12),
        if (expense.isNotEmpty) ...[
          _buildSectionHeader(
            l10n.translate('expense'),
            expense.length,
            NeoColors.secondary,
            ink,
          ),
          const SizedBox(height: 12),
          for (final c in expense)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildCategoryTile(c, ink, l10n),
            ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ink = Neo.ink(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(l10n.translate('custom_category'),
            style: NeoText.display(18, color: ink)),
      ),
      body: _buildBody(ink, l10n),
      floatingActionButton: NeoFab(
        icon: LucideIcons.plus,
        color: NeoColors.primary,
        onTap: () => _showFormDialog(),
      ),
    );
  }
}
