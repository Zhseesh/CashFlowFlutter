import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sprung/sprung.dart';
import '../l10n/app_localizations.dart';
import '../theme/neo_theme.dart';
import '../widgets/neo_navbar.dart';
import '../widgets/spring_open_container.dart';
import 'dashboard_screen.dart';
import 'analytics_screen.dart';
import 'reports_screen.dart';
import 'transaction_form_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _fabVisible = true;
  final _screens = const [DashboardScreen(), AnalyticsScreen(), ReportsScreen()];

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
            child: IndexedStack(index: _index, children: _screens),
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

class _DashboardFabState extends State<_DashboardFab> {
  final GlobalKey<SpringOpenContainerState<Object?>> _containerKey =
      GlobalKey();
  bool _pressed = false;

  void _open() {
    if (_pressed) setState(() => _pressed = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _containerKey.currentState?.openContainer();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ink = Neo.ink(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () {
        if (_pressed) setState(() => _pressed = false);
      },
      onTap: _open,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: _pressed
            ? Matrix4.translationValues(8, 8, 0)
            : Matrix4.identity(),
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
          closedShadows: _pressed ? null : NeoShadows.lg(ink),
          closedElevation: 0,
          openElevation: 0,
          transitionDuration: const Duration(milliseconds: 500),
          curve: Sprung.overDamped,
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
      ),
    );
  }
}