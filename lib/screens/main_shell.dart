import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../l10n/app_localizations.dart';
import '../theme/neo_theme.dart';
import '../widgets/neo_navbar.dart';
import '../widgets/spring_open_container.dart';
import 'dashboard_screen.dart';
import 'analytics_screen.dart';
import 'reports_screen.dart';
import 'transaction_form_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    this.balanceCardKey,
    this.dashboardAnimationsReady = true,
  });

  /// Optional key so SplashGate bisa mengukur posisi BalanceCard untuk
  /// animasi landing.
  final Key? balanceCardKey;

  /// Menahan animasi Dashboard sampai animasi splash selesai.
  final bool dashboardAnimationsReady;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _fabVisible = true;

  void _setFabVisible(bool visible) {
    if (_fabVisible != visible) setState(() => _fabVisible = visible);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Keyboard detection without causing nested-Scaffold double inset (~120px
    // white gap between content and keyboard). MainShell keeps
    // resizeToAvoidBottomInset: false; removeViewInsets only affects the body
    // so keyboard detection stays accurate.
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    final fabVisible = _fabVisible && !keyboardVisible;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification) {
            _setFabVisible(false);
          } else if (notification is ScrollEndNotification) {
            _setFabVisible(true);
          }
          return false;
        },
        child: MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          child: MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: IndexedStack(
              index: _index,
              children: [
                DashboardScreen(
                  balanceCardKey: widget.balanceCardKey,
                  animationsReady: widget.dashboardAnimationsReady,
                ),
                const AnalyticsScreen(),
                const ReportsScreen(),
              ],
            ),
          ),
        ),
      ),

      // FAB Neo — hanya di tab Dashboard (index 0), duduk di atas navbar
      // Sembunyi saat scroll, muncul saat berhenti, dan tidak ikut naik saat keyboard muncul.
      floatingActionButton: _index == 0
          ? IgnorePointer(
              ignoring: !fabVisible,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                offset: fabVisible ? Offset.zero : const Offset(0, 1.6),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: fabVisible ? 1 : 0,
                  child: const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: _DashboardFab(),
                  ),
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      // Navbar Neo dengan 3 tab + animasi expanding label
      bottomNavigationBar: NeoNavbar(
        currentIndex: _index,
        onTap: (i) => setState(() {
          FocusManager.instance.primaryFocus?.unfocus();
          _index = i;
          if (i == 0) _fabVisible = true;
        }),
        items: [
          NeoNavItem(
            icon: LucideIcons.layoutGrid,
            label: l10n.translate('dashboard'),
          ),
          NeoNavItem(
            icon: LucideIcons.barChart3,
            label: l10n.translate('analytics'),
          ),
          NeoNavItem(
            icon: LucideIcons.fileText,
            label: l10n.translate('reports'),
          ),
        ],
      ),
    );
  }
}

class _DashboardFab extends StatefulWidget {
  const _DashboardFab();

  @override
  State<_DashboardFab> createState() => _DashboardFabState();
}

class _DashboardFabState extends State<_DashboardFab>
    with SingleTickerProviderStateMixin {
  final GlobalKey<SpringOpenContainerState<Object?>> _containerKey =
      GlobalKey();
  late final AnimationController _pressController;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _open() {
    // Pertahankan FAB dalam posisi ditekan selama route terbuka. Saat route
    // ditutup, morph akan mendarat di posisi ditekan tersebut, lalu FAB
    // dianimasikan kembali ke kondisi onTap = false.
    _pressController.value = 1;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final container = _containerKey.currentState;
      if (container == null) return;
      await container.openContainer();
      if (!mounted) return;
      _pressController.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ink = Neo.ink(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _pressController.forward(),
      onTapUp: (_) => _pressController.reverse(),
      onTapCancel: () => _pressController.reverse(),
      onTap: _open,
      child: AnimatedBuilder(
        animation: _pressController,
        builder: (context, _) {
          final t = _pressController.value;
          return Transform.translate(
            offset: Offset(8 * t, 8 * t),
            child: SpringOpenContainer<Object?>(
              key: _containerKey,
              tappable: false,
              closedColor: NeoColors.secondary,
              openColor: Neo.canvas(context),
              closedShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: ink, width: 6),
              ),
              openShape: const RoundedRectangleBorder(),
              closedShadows: t == 0
                  ? NeoShadows.lg(ink)
                  : t == 1
                  ? null
                  : BoxShadow.lerpList(NeoShadows.lg(ink), null, t),
              closedElevation: 0,
              openElevation: 0,
              transitionDuration: const Duration(milliseconds: 700),
              transitionType: ContainerTransitionType.fadeThrough,
              middleColor: Neo.canvas(context),
              closedBuilder: (ctx, open) => const SizedBox(
                width: 60,
                height: 60,
                child: Center(
                  child: Icon(
                    LucideIcons.plus,
                    size: 27,
                    color: Colors.white,
                  ),
                ),
              ),
              openBuilder: (ctx, action) => const TransactionFormScreen(),
            ),
          );
        },
      ),
    );
  }
}