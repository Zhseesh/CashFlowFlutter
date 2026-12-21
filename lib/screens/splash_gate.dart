import 'package:material_ui/material_ui.dart';
import 'package:sprung/sprung.dart';

import '../theme/neo_theme.dart';
import 'main_shell.dart';
import 'splash_screen.dart';

/// Menampilkan splash di atas [MainShell], lalu me-morph layar amber solid
/// menjadi [BalanceCard] di Dashboard agar transisi terasa menyatu.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with TickerProviderStateMixin {
  final _balanceCardKey = GlobalKey();

  late final AnimationController _morph = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
  );
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 170),
  );

  bool _splashVisible = true;
  bool _landing = false;
  bool _dashboardAnimationsReady = false;
  Rect? _balanceRect;

  @override
  void dispose() {
    _morph.dispose();
    _reveal.dispose();
    super.dispose();
  }

  void _onSplashFinished() {
    final renderObject = _balanceCardKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      setState(() {
        _splashVisible = false;
        _dashboardAnimationsReady = true;
      });
      return;
    }

    final rect =
        renderObject.localToGlobal(Offset.zero) & renderObject.size;
    setState(() {
      _splashVisible = false;
      _landing = true;
      _balanceRect = rect;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _morph.forward(from: 0);
      if (!mounted) return;
      await _reveal.forward(from: 0);
      if (!mounted) return;
      setState(() {
        _landing = false;
        _dashboardAnimationsReady = true;
      });
    });
  }

  Widget _buildMorphOverlay(BuildContext context) {
    final target = _balanceRect;
    if (target == null) return const SizedBox.shrink();

    final screen = Offset.zero & MediaQuery.sizeOf(context);
    final ink = Neo.ink(context);

    return AnimatedBuilder(
      animation: Listenable.merge([_morph, _reveal]),
      builder: (context, _) {
        final t = Sprung.overDamped.transform(_morph.value).clamp(0.0, 1.0);
        final rect = Rect.lerp(screen, target, t)!;
        final opacity = 1 - _reveal.value;

        return Positioned.fromRect(
          rect: rect,
          child: Opacity(
            opacity: opacity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: NeoColors.primary,
                borderRadius: BorderRadius.circular(NeoRadius.lg * t),
                border: t <= 0
                    ? null
                    : Border.all(
                        color: ink.withValues(alpha: t),
                        width: 6 * t,
                      ),
                boxShadow: [
                  BoxShadow(
                    color: ink.withValues(alpha: t),
                    offset: Offset(7 * t, 7 * t),
                    blurRadius: 0,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final interactionBlocked = _splashVisible || _landing;

    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          ignoring: interactionBlocked,
          child: MainShell(
            balanceCardKey: _balanceCardKey,
            dashboardAnimationsReady: _dashboardAnimationsReady,
          ),
        ),
        if (_splashVisible)
          Positioned.fill(
            child: SplashScreen(onFinished: _onSplashFinished),
          ),
        if (_landing && _balanceRect != null)
          _buildMorphOverlay(context),
      ],
    );
  }
}
