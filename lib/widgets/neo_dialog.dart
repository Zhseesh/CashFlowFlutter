import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../theme/neo_theme.dart';

Future<T?> showNeoDialog<T>({
  required BuildContext context,
  required Widget child,
}) async {
  final dismissed = Completer<void>();
  final result = await showDialog<T>(
    context: context,
    builder: (ctx) {
      final ink = Neo.ink(ctx);
      return _DialogDismissalTracker(
        onDismissed: () {
          if (!dismissed.isCompleted) dismissed.complete();
        },
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Neo.paper(ctx),
              borderRadius: BorderRadius.circular(NeoRadius.lg),
              border: NeoBorders.xl(ink),
              boxShadow: NeoShadows.xl(ink),
            ),
            child: child,
          ),
        ),
      );
    },
  );
  // Wait until the dialog route has finished its reverse transition before
  // handing the result to callers. Otherwise a caller that pops the route
  // underneath (for example the transaction form) starts a second full-screen
  // animation while the dialog is still fading out.
  await dismissed.future;
  return result;
}

class _DialogDismissalTracker extends StatefulWidget {
  const _DialogDismissalTracker({
    required this.onDismissed,
    required this.child,
  });

  final VoidCallback onDismissed;
  final Widget child;

  @override
  State<_DialogDismissalTracker> createState() =>
      _DialogDismissalTrackerState();
}

class _DialogDismissalTrackerState extends State<_DialogDismissalTracker> {
  ModalRoute<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      _route?.animation?.removeStatusListener(_handleStatus);
      _route = route;
      _route?.animation?.addStatusListener(_handleStatus);
    }
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) {
      widget.onDismissed();
    }
  }

  @override
  void dispose() {
    _route?.animation?.removeStatusListener(_handleStatus);
    widget.onDismissed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class NeoDialogTitle extends StatelessWidget {
  final String text;
  const NeoDialogTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(text.toUpperCase(),
          style: NeoText.display(16, color: Neo.ink(context))),
    );
  }
}

class NeoDialogActions extends StatelessWidget {
  final List<Widget> children;
  const NeoDialogActions({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    // Jika tombol lebih dari 2, tumpuk ke bawah (Column) agar rapi
    if (children.length > 2) {
      return Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              children[i],
            ]
          ],
        ),
      );
    }

    // Jika 1 atau 2 tombol, sejajarkan ke kanan (Row)
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            children[i],
          ],
        ],
      ),
    );
  }
}