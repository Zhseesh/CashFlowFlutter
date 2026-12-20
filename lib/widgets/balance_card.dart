import 'package:flutter_number_flow/flutter_number_flow.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../l10n/app_localizations.dart';
import '../theme/neo_theme.dart';
import '../utils/app_state.dart';
import '../utils/formatters.dart';

class BalanceCard extends StatefulWidget {
  final double balance;
  final double income;
  final double expense;

  const BalanceCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  double? _previousBalance;

  @override
  void initState() {
    super.initState();
    // Nilai awal = balance itu sendiri → frame pertama tidak animasi
    _previousBalance = widget.balance;
  }

  @override
  void didUpdateWidget(covariant BalanceCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Hanya set previous jika balance benar-benar berubah
    if (oldWidget.balance != widget.balance) {
      _previousBalance = oldWidget.balance;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = Neo.ink(context);

    return ValueListenableBuilder<bool>(
      valueListenable: AppState.hideBalance,
      builder: (context, isHidden, _) {
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: NeoColors.primary,
            borderRadius: BorderRadius.circular(NeoRadius.lg),
            border: NeoBorders.xl(ink),
            boxShadow: NeoShadows.md(ink),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.translate('current_balance').toUpperCase(),
                    style: NeoText.label(11, color: NeoColors.inkLight),
                  ),
                  GestureDetector(
                    onTap: () => AppState.hideBalance.value = !isHidden,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: NeoColors.paperLight,
                        border: NeoBorders.thin(ink),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        isHidden ? LucideIcons.eyeOff : LucideIcons.eye,
                        size: 16,
                        color: NeoColors.inkLight,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              isHidden
                  ? Text(
                      'IDR ••••',
                      style: NeoText.display(30, color: NeoColors.inkLight),
                    )
                  : NumberFlow(
                      value: widget.balance,
                      previousValue: _previousBalance,
                      format: const NumberFlowFormat(
                        prefix: 'IDR ',
                        locale: 'id_ID',
                        minimumFractionDigits: 2,
                        maximumFractionDigits: 2,
                      ),
                      animationStyle: NumberFlowAnimation.slide,
                      duration: const Duration(milliseconds: 2000),
                      textStyle: NeoText.display(30, color: NeoColors.inkLight),
                    ),
              const SizedBox(height: 20),
              // Mini row income / expense
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: NeoColors.paperLight,
                  border: NeoBorders.thin(ink),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildMini(
                        icon: LucideIcons.arrowDown,
                        label: l10n.translate('income'),
                        value: isHidden ? 'IDR ••••' : formatCurrency(widget.income),
                        color: NeoColors.accent,
                      ),
                    ),
                    Container(
                      width: 2,
                      height: 36,
                      color: ink,
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    Expanded(
                      child: _buildMini(
                        icon: LucideIcons.arrowUp,
                        label: l10n.translate('expense'),
                        value: isHidden ? 'IDR ••••' : formatCurrency(widget.expense),
                        color: NeoColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMini({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color,
            border: NeoBorders.thin(NeoColors.inkLight),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 12, color: ThemeData.estimateBrightnessForColor(color) == Brightness.dark ? Colors.white : NeoColors.inkLight),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: NeoText.label(9, color: NeoColors.inkLight),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: NeoText.body(12, weight: FontWeight.w700, color: NeoColors.inkLight),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}