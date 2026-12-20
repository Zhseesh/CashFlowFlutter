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

class _CategoryManagementScreenState extends State<CategoryManagementScreen>
    with SingleTickerProviderStateMixin {
  final _repo = CashFlowRepository();
  late TabController _tabController;

  List<Category> _incomeCategories = [];
  List<Category> _expenseCategories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final inc = await _repo.getCategories(type: 'INCOME');
    final exp = await _repo.getCategories(type: 'EXPENSE');
    if (!mounted) return;
    setState(() {
      _incomeCategories = inc;
      _expenseCategories = exp;
      _loading = false;
    });
  }

  Future<void> _showFormDialog({Category? existing, required String type}) async {
    final l10n = AppLocalizations.of(context)!;
    final ctrl = TextEditingController(text: existing?.name ?? '');
    final colorHex = type == 'INCOME' ? '#10B981' : '#EF4444';
    final iconName = type == 'INCOME' ? 'salary' : 'food';

    final name = await showNeoDialog<String>(
      context: context,
      child: Column(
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
          NeoDialogActions(
            children: [
              NeoButton(
                label: l10n.translate('cancel'),
                variant: NeoButtonVariant.secondary,
                onPressed: () => Navigator.pop(context),
              ),
              NeoButton(
                label: l10n.translate('save'),
                onPressed: () => Navigator.pop(context, ctrl.text.trim()),
              ),
            ],
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;

    if (existing == null) {
      await _repo.insertCategory(Category(
          name: name, type: type, iconName: iconName, colorHex: colorHex));
    } else {
      await _repo.updateCategory(Category(
          id: existing.id,
          name: name,
          type: type,
          iconName: iconName,
          colorHex: colorHex));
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

  Widget _buildList(List<Category> categories, String type) {
    final ink = Neo.ink(context);
    final l10n = AppLocalizations.of(context)!;
    final color = type == 'INCOME' ? NeoColors.accent : NeoColors.secondary;

    if (categories.isEmpty) {
      return Center(
        child: Text(l10n.translate('no_categories'),
            style: NeoText.body(13, color: ink.withValues(alpha: 0.5))),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final c = categories[i];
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
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  border: NeoBorders.thin(ink),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  type == 'INCOME'
                      ? LucideIcons.arrowDownLeft
                      : LucideIcons.arrowUpRight,
                  size: 18,
                  color: type == 'INCOME' ? NeoColors.inkLight : Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(c.name,
                    style:
                        NeoText.body(14, weight: FontWeight.w700, color: ink)),
              ),
              IconButton(
                icon: Icon(LucideIcons.pencil,
                    size: 18, color: ink.withValues(alpha: 0.7)),
                onPressed: () => _showFormDialog(existing: c, type: type),
              ),
              IconButton(
                icon: const Icon(LucideIcons.trash2,
                    size: 18, color: NeoColors.neutral),
                onPressed: () => _deleteCategory(c),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabBar(Color ink, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Neo.paper(context),
        borderRadius: BorderRadius.circular(NeoRadius.reg),
        border: NeoBorders.thick(ink),
        boxShadow: NeoShadows.sm(ink),
      ),
      child: AnimatedBuilder(
        animation: _tabController,
        builder: (context, _) {
          return Row(
            children: [
              _buildTab(
                0,
                LucideIcons.arrowDownLeft,
                l10n.translate('income'),
                ink,
              ),
              const SizedBox(width: 6),
              _buildTab(
                1,
                LucideIcons.arrowUpRight,
                l10n.translate('expense'),
                ink,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTab(int index, IconData icon, String label, Color ink) {
    final active = _tabController.index == index;
    final fg = active ? NeoColors.inkLight : ink.withValues(alpha: 0.6);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _tabController.animateTo(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: active ? NeoColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: active
                ? NeoBorders.reg(ink)
                : Border.all(color: Colors.transparent, width: 3),
            boxShadow: active ? NeoShadows.sm(ink) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NeoText.label(11, color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: _buildTabBar(ink, l10n),
        ),
      ),
      body: _loading
          ? Center(child: const NeoSkeletonList(count: 15))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildList(_incomeCategories, 'INCOME'),
                _buildList(_expenseCategories, 'EXPENSE'),
              ],
            ),
      floatingActionButton: NeoFab(
        icon: LucideIcons.plus,
        color: NeoColors.primary,
        onTap: () {
          final type = _tabController.index == 0 ? 'INCOME' : 'EXPENSE';
          _showFormDialog(type: type);
        },
      ),
    );
  }
}