import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/neo_theme.dart';
import 'main_shell.dart';

// Warna diambil dari logo dompet Cash Flow (ic_launcher).
const _amber = NeoColors.primary; // latar logo = warna BalanceCard
const _ink = Color(0xFF2B1D00); // badan dompet, koin, kancing
const _cream = Color(0xFFFFF3D0); // kartu & kancing
const _stitch = Color(0xFFA97A00); // jahitan putus-putus

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.onFinished});

  /// Dipanggil setelah animasi splash selesai, tepat saat layar sudah
  /// memudar ke warna amber solid. SplashGate memakai callback ini untuk
  /// morph layar amber ke BalanceCard.
  final VoidCallback? onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // 1. dompet muncul + kartu naik   2. wordmark naik   3. zoom-through
  late final AnimationController _build = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  late final AnimationController _word = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final AnimationController _zoom = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  // Konten memudar ke background amber solid sebelum landing, supaya
  // frame akhir splash sama persis dengan warna BalanceCard.
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
  );

  // Lebar logo di layar (tinggi mengikuti rasio gambar 540 x 456).
  static const double _markWidth = 170;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    await _build.forward();
    await _word.forward();
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    await _zoom.forward(); // badan dompet memenuhi layar
    if (!mounted) return;
    await _fade.forward(); // memudar ke amber solid
    if (!mounted) return;
    _landToDashboard();
  }

  // ╔════════════════════════════════════════════════════════════╗
  // ║  ★★★  LANDING TERAKHIR  ★★★                                ║
  // ║  Splash selesai dan mendarat di MainShell (DashboardScreen  ║
  // ║  di tab pertama). SplashGate lalu me-morph layar amber ini ║
  // ║  menjadi BalanceCard yang memiliki warna sama.             ║
  // ╚════════════════════════════════════════════════════════════╝
  void _landToDashboard() {
    if (widget.onFinished != null) {
      widget.onFinished!();
      return;
    }
    // Fallback bila SplashScreen dipakai langsung sebagai home.
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => const MainShell(),
        transitionDuration: const Duration(milliseconds: 350),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }
  // ───────────────────── akhir LANDING TERAKHIR ─────────────────────

  @override
  void dispose() {
    _build.dispose();
    _word.dispose();
    _zoom.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final markHeight =
        _markWidth * _NativeLogoPainter.designH / _NativeLogoPainter.designW;

    // Badan dompet = 476 x 323 dari area 540 x 456. Skala akhir dihitung
    // supaya sisi terpendek badan dompet melebihi diagonal layar.
    final bodyMinPx = _markWidth * 323 / _NativeLogoPainter.designW;
    final screenDiag = math.sqrt(
      screen.width * screen.width + screen.height * screen.height,
    );
    final maxScale = screenDiag / bodyMinPx * 1.2;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: _amber,
        body: Center(
          child: AnimatedBuilder(
            animation: Listenable.merge([_build, _word, _zoom, _fade]),
            builder: (context, _) {
              final zoomT = Curves.easeInCubic.transform(_zoom.value);
              final scale = 1 + (maxScale - 1) * zoomT;

              // Wordmark menutup lagi di awal zoom supaya dompet kembali
              // ke tengah layar.
              final wordT =
                  Curves.easeOutCubic.transform(_word.value) *
                  (1 - (_zoom.value * 4).clamp(0.0, 1.0));
              final contentOpacity = 1 - Curves.easeIn.transform(_fade.value);

              return Opacity(
                opacity: contentOpacity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: scale,
                      alignment: _NativeLogoPainter.bodyAlignment,
                      child: SizedBox(
                        width: _markWidth,
                        height: markHeight,
                        child: CustomPaint(
                          painter: _NativeLogoPainter(progress: _build.value),
                        ),
                      ),
                    ),
                    ClipRect(
                      child: Align(
                        alignment: Alignment.topCenter,
                        heightFactor: wordT,
                        child: Opacity(
                          opacity: wordT,
                          child: Transform.translate(
                            offset: Offset(0, 18 * (1 - wordT)),
                            child: const Padding(
                              padding: EdgeInsets.only(top: 22),
                              child: _Wordmark(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Cash Flow',
          style: NeoText.display(
            36,
            color: _ink,
          ).copyWith(letterSpacing: -0.8, height: 1),
        ),
        const SizedBox(height: 8),
        Text(
          'Pengelola Keuangan',
          style: NeoText.label(
            12,
            color: const Color(0xB32B1D00),
          ).copyWith(letterSpacing: 2),
        ),
      ],
    );
  }
}

/// Logo dompet, digambar ulang dari ic_launcher (koordinat desain 1024 px,
/// dipotong ke area 540 x 456 di sekitar dompet).
class _NativeLogoPainter extends CustomPainter {
  _NativeLogoPainter({required this.progress});

  final double progress; // 0..1 dari _build

  static const double designW = 540;
  static const double designH = 456;
  static const double _originX = 240;
  static const double _originY = 270;

  // Titik tengah badan dompet (491, 554) dalam bentuk Alignment, dipakai
  // sebagai pusat zoom.
  static const Alignment bodyAlignment = Alignment(
    (491.5 - _originX) / designW * 2 - 1,
    (554 - _originY) / designH * 2 - 1,
  );

  double _seg(double begin, double end, Curve curve) {
    final t = ((progress - begin) / (end - begin)).clamp(0.0, 1.0);
    return curve.transform(t);
  }

  Path _dashed(Path src, double dash, double gap) {
    final out = Path();
    for (final m in src.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        out.addPath(
          m.extractPath(d, math.min(d + dash, m.length)),
          Offset.zero,
        );
        d += dash + gap;
      }
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / designW);
    canvas.translate(-_originX, -_originY);

    final body = _seg(0.0, 0.45, Curves.easeOutBack);
    final card = _seg(0.25, 0.90, Curves.elasticOut);
    final clasp = _seg(0.55, 1.0, Curves.easeOutBack);

    // ── Kartu + koin (di belakang badan, naik keluar dari dompet) ──
    if (progress > 0.25) {
      canvas.save();
      canvas.translate(0, 120 * (1 - card));
      canvas.translate(493, 402);
      canvas.rotate(-6.8 * math.pi / 180);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-181, -100, 362, 200),
          const Radius.circular(22),
        ),
        Paint()..color = _cream,
      );
      canvas.restore();

      // Koin: lingkaran luar + titik tengah
      canvas.save();
      canvas.translate(0, 120 * (1 - card));
      canvas.drawCircle(
        const Offset(490, 380),
        39,
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10,
      );
      canvas.drawCircle(const Offset(490, 380), 10, Paint()..color = _ink);
      canvas.restore();
    }

    // ── Badan dompet + jahitan ──
    if (body > 0) {
      canvas.save();
      canvas.translate(491.5, 554);
      canvas.scale(body);
      canvas.translate(-491.5, -554);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(254, 393, 730, 716),
          const Radius.circular(62),
        ),
        Paint()..color = _ink,
      );

      final stitchPath = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(282, 421, 702, 688),
            const Radius.circular(36),
          ),
        );
      canvas.drawPath(
        _dashed(stitchPath, 14, 11),
        Paint()
          ..color = _stitch
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5,
      );
      canvas.restore();
    }

    // ── Kancing (pil krem + titik) ──
    if (clasp > 0) {
      canvas.save();
      canvas.translate(668, 550);
      canvas.scale(clasp);
      canvas.translate(-668, -550);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(566, 495, 770, 605),
          const Radius.circular(55),
        ),
        Paint()..color = _cream,
      );
      canvas.drawCircle(const Offset(653, 550), 22, Paint()..color = _ink);
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_NativeLogoPainter old) => old.progress != progress;
}
