import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/neo_theme.dart';
import 'main_shell.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedSplashScreen(
      duration: 1700,
      animationDuration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      splash: const _SplashBrand(),
      nextScreen: const MainShell(),
      splashTransition: SplashTransition.fadeTransition,
      pageTransitionType: PageTransitionType.fade,
      backgroundColor: Neo.paper(context),
      splashIconSize: 240,
    );
  }
}

class _SplashBrand extends StatefulWidget {
  const _SplashBrand();

  @override
  State<_SplashBrand> createState() => _SplashBrandState();
}

class _SplashBrandState extends State<_SplashBrand>
    with SingleTickerProviderStateMixin {
  static const _logoBig = 190.0;
  static const _logoSmall = 72.0;
  static const _gap = 14.0;

  late final AnimationController _controller;
  late final Animation<double> _shrink;
  late final Animation<double> _reveal;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..forward();
    _shrink = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.25, 0.72, curve: Curves.easeInOutCubic),
    );
    _reveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 0.85, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ink = Neo.ink(context);
    final textStyle = NeoText.display(26, color: ink);

    return SizedBox(
      width: double.infinity,
      height: 240,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final shrink = _shrink.value;
          final reveal = _reveal.value;
          final textPainter = TextPainter(
            text: TextSpan(text: 'Cash Flow', style: textStyle),
            textDirection: Directionality.of(context),
            maxLines: 1,
          )..layout();

          final groupWidth = _logoSmall + _gap + textPainter.width;
          final finalLogoDx = -groupWidth / 2 + _logoSmall / 2;
          final finalTextLeft = -groupWidth / 2 + _logoSmall + _gap;

          final logoSize = _logoBig + (_logoSmall - _logoBig) * shrink;
          final logoDx = finalLogoDx * shrink;

          return LayoutBuilder(
            builder: (context, constraints) {
              final centerX = constraints.maxWidth / 2;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: centerX + logoDx - logoSize / 2,
                    top: 120 - logoSize / 2,
                    width: logoSize,
                    height: logoSize,
                    child: Image.asset(
                      'assets/icon/icon.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  Positioned(
                    left: centerX + finalTextLeft,
                    top: 120 - textPainter.height / 2,
                    child: Transform.translate(
                      offset: Offset(-20 * (1 - reveal), 0),
                      child: Opacity(
                        opacity: reveal,
                        child: ClipRect(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            widthFactor: reveal,
                            child: Text(
                              'Cash Flow',
                              maxLines: 1,
                              softWrap: false,
                              style: textStyle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
