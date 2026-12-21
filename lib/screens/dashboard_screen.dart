import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../data/cashflow_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/transaction.dart';
import '../theme/neo_theme.dart';
import '../utils/app_events.dart';
import '../utils/app_state.dart';
import '../utils/formatters.dart';
import '../utils/theme_manager.dart';
import '../utils/wallet_icons.dart';
import '../widgets/balance_card.dart';
import '../widgets/neo_button.dart';
import '../widgets/neo_chip.dart';
import '../widgets/neo_input.dart';
import '../widgets/neo_skeleton.dart';
import '../widgets/neo_fab.dart';
import '../widgets/spring_open_container.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_form_screen.dart';
import 'wallet_management_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.balanceCardKey,
    this.animationsReady = true,
  });

  final Key? balanceCardKey;

  /// False selama splash/landing masih berjalan agar animasi Dashboard
  /// dimulai setelah splash selesai.
  final bool animationsReady;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _repo = CashFlowRepository();

  double _balance = 0;
  double _incomeTotal = 0;
  double _expenseTotal = 0;
  List<TransactionRecord> _transactions = [];
  bool _loading = true;
  int _loadRequest = 0;

  final _searchCtrl = TextEditingController();
  DateTimeRange? _dateRange;
  bool get _isFiltering => _searchCtrl.text.isNotEmpty || _dateRange != null;

  @override
  void initState() {
    super.initState();
    AppEvents.dataChanged.addListener(_load);
    AppState.activeWallet.addListener(_onWalletChanged);
    _load();
  }

  @override
  void dispose() {
    AppEvents.dataChanged.removeListener(_load);
    AppState.activeWallet.removeListener(_onWalletChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onWalletChanged() {
    _searchCtrl.clear();
    setState(() => _dateRange = null);
    _load();
  }

  Future<void> _load() async {
    final request = ++_loadRequest;
    final walletId = AppState.activeWalletId;
    if (walletId == null) {
      if (!mounted) return;
      setState(() {
        _balance = 0;
        _incomeTotal = 0;
        _expenseTotal = 0;
        _transactions = [];
        _loading = false;
      });
      return;
    }

    final dateRange = _dateRange;
    final searchQuery = _searchCtrl.text;
    final filtering = searchQuery.isNotEmpty || dateRange != null;

    final (awal, inc, exp, txs) = await (
      _repo.getSaldoAwal(walletId),
      _repo.totalByType('INCOME', walletId: walletId),
      _repo.totalByType('EXPENSE', walletId: walletId),
      _repo.getTransactions(
        walletId: walletId,
        from: dateRange?.start,
        to: dateRange?.end != null
            ? DateTime(dateRange!.end.year, dateRange.end.month,
                dateRange.end.day, 23, 59, 59)
            : null,
        searchQuery: searchQuery,
        limit: filtering ? 10000 : 5,
      ),
    ).wait;

    if (!mounted || request != _loadRequest) return;
    setState(() {
      _balance = awal + inc - exp;
      _incomeTotal = inc;
      _expenseTotal = exp;
      _transactions = txs;
      _loading = false;
    });
  }

  void _openWalletManagement() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const WalletManagementScreen()));
  }

  Widget _buildThemeToggle(
    BuildContext context,
    AppLocalizations l10n,
    bool isDark,
  ) {
    return Tooltip(
      message: l10n.translate(isDark ? 'day_mode' : 'night_mode'),
      child: NeoFab(
        key: ValueKey(isDark),
        icon: isDark ? LucideIcons.moon : LucideIcons.sun,
        color: isDark ? NeoColors.secondary : NeoColors.primary,
        size: 44,
        radius: 12,
        onTap: () => ThemeManager.setTheme(
          isDark ? ThemeMode.light : ThemeMode.dark,
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
      _load();
    }
  }

  Widget _buildTransactionTile(
    BuildContext context,
    TransactionRecord t,
    Color ink,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SpringOpenContainer(
        key: ValueKey(t.id ?? t.dateMillis),
        closedColor: Neo.paper(context),
        openColor: Neo.canvas(context),
        closedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NeoRadius.reg),
          side: BorderSide(color: ink, width: 3),
        ),
        openShape: const RoundedRectangleBorder(),
        closedShadows: NeoShadows.sm(ink),
        closedElevation: 0,
        openElevation: 0,
        transitionDuration: const Duration(milliseconds: 700),
        transitionType: ContainerTransitionType.fadeThrough,
        middleColor: Neo.canvas(context),
        closedBuilder: (ctx, open) => Padding(
          padding: const EdgeInsets.all(12),
          child: TransactionTileContent(transaction: t),
        ),
        openBuilder: (ctx, action) => TransactionFormScreen(editing: t),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ink = Neo.ink(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _load,
          color: NeoColors.primary,
          backgroundColor: ink,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: [
              // ── HEADER: wallet switcher + settings button ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: _openWalletManagement,
                        child: ValueListenableBuilder(
                          valueListenable: AppState.activeWallet,
                          builder: (context, wallet, _) {
                            final icon = walletIconFromName(
                                wallet?.iconName ?? 'wallet');
                            final color = walletColorFromHex(
                                wallet?.colorHex ?? '#FFB400');
                            final iColor = walletIconColorFromHex(
                                wallet?.colorHex ?? '#FFB400');
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: color,
                                    border: NeoBorders.thin(ink),
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: NeoShadows.sm(ink),
                                  ),
                                  child: Icon(
                                    icon,
                                    size: 16,
                                    color: iColor,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    wallet?.name ??
                                        l10n.translate('main_wallet'),
                                    style: NeoText.display(22, color: ink),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(LucideIcons.chevronDown,
                                    size: 22, color: ink),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _buildThemeToggle(context, l10n, isDark),
                  const SizedBox(width: 10),
                  NeoFab(
                    icon: LucideIcons.settings,
                    color: NeoColors.tertiary,
                    size: 44,
                    radius: 12,
                    onTap: _openSettings,
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // ── BALANCE CARD ──
              BalanceCard(
                key: widget.balanceCardKey,
                balance: widget.animationsReady ? _balance : 0,
                income: _incomeTotal,
                expense: _expenseTotal,
              ),
              const SizedBox(height: 22),

              // ── SEARCH BAR ──
              NeoInput(
                controller: _searchCtrl,
                hint: l10n.translate('search_hint'),
                prefixIcon: LucideIcons.search,
                isSearch: true,
                onChanged: (_) => _load(),
                suffix: IconButton(
                  icon: Icon(LucideIcons.calendar, size: 20, color: ink),
                  onPressed: _pickDateRange,
                ),
              ),

              // ── FILTER CHIP ──
              if (_isFiltering)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (_dateRange != null)
                        NeoChip(
                          emoji: '📅',
                          label:
                              '${formatDate(_dateRange!.start)} - ${formatDate(_dateRange!.end)}',
                          onDeleted: () {
                            setState(() => _dateRange = null);
                            _load();
                          },
                        ),
                      NeoButton(
                        label: l10n.translate('reset'),
                        variant: NeoButtonVariant.ghost,
                        compact: true,
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _dateRange = null);
                          _load();
                        },
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // ── SECTION HEADER ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.translate('recent_transactions').toUpperCase(),
                    style: NeoText.display(16, color: ink),
                  ),
                  if (_isFiltering)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: NeoColors.neutral,
                        borderRadius: BorderRadius.circular(6),
                        border: NeoBorders.thin(ink),
                      ),
                      child: Text(
                        '${_transactions.length}',
                        style: NeoText.label(10, color: ThemeData.estimateBrightnessForColor(NeoColors.neutral) == Brightness.dark ? Colors.white : NeoColors.inkLight),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // ── TRANSACTIONS ──
              if (_loading)
                const NeoSkeletonList(count: 5)
              else if (_transactions.isEmpty)
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Neo.paper(context),
                    borderRadius: BorderRadius.circular(NeoRadius.lg),
                    border: NeoBorders.reg(ink),
                    boxShadow: NeoShadows.sm(ink),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: NeoColors.tertiary,
                          borderRadius: BorderRadius.circular(16),
                          border: NeoBorders.reg(ink),
                        ),
                        child: Icon(
                          _isFiltering ? LucideIcons.searchX : LucideIcons.receipt,
                          size: 30,
                          color: NeoColors.inkLight,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.translate('no_transactions'),
                        style: NeoText.body(14, weight: FontWeight.w700, color: ink),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.translate('no_transactions_sub'),
                        style: NeoText.body(12,
                            color: ink.withValues(alpha: 0.6)),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else if (!widget.animationsReady)
                Opacity(
                  opacity: 0,
                  child: IgnorePointer(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: _transactions
                          .map((t) => _buildTransactionTile(context, t, ink))
                          .toList(),
                    ),
                  ),
                )
              else
                AnimationLimiter(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: _transactions.indexed.map((entry) {
                      final index = entry.$1;
                      final t = entry.$2;
                      return AnimationConfiguration.staggeredList(
                        key: ValueKey(t.id ?? t.dateMillis),
                        position: index,
                        duration: const Duration(milliseconds: 375),
                        child: SlideAnimation(
                          verticalOffset: 24,
                          curve: Curves.easeOutCubic,
                          child: FadeInAnimation(
                            curve: Curves.easeOutCubic,
                            child: _buildTransactionTile(context, t, ink),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

            ],
          ),
        ),
      ),
    );
  }
}