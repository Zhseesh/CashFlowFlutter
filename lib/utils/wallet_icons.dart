import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class WalletIconOption {
  final String name;
  final IconData icon;
  const WalletIconOption(this.name, this.icon);
}

class WalletColorOption {
  final String hex;
  final Color color;
  final Color iconColor;
  const WalletColorOption(this.hex, this.color, this.iconColor);
}

final List<WalletIconOption> walletIconOptions = [
  WalletIconOption('wallet', LucideIcons.wallet),
  WalletIconOption('piggy_bank', LucideIcons.piggyBank),
  WalletIconOption('credit_card', LucideIcons.creditCard),
  WalletIconOption('banknote', LucideIcons.banknote),
  WalletIconOption('coins', LucideIcons.coins),
  WalletIconOption('landmark', LucideIcons.landmark),
  WalletIconOption('briefcase', LucideIcons.briefcase),
  WalletIconOption('gift', LucideIcons.gift),
  WalletIconOption('target', LucideIcons.target),
  WalletIconOption('rocket', LucideIcons.rocket),
  WalletIconOption('smartphone', LucideIcons.smartphone),
  WalletIconOption('home', LucideIcons.home),
  WalletIconOption('shopping_bag', LucideIcons.shoppingBag),
  WalletIconOption('car', LucideIcons.car),
  WalletIconOption('book', LucideIcons.book),
  WalletIconOption('coffee', LucideIcons.coffee),
  WalletIconOption('heart', LucideIcons.heart),
  WalletIconOption('star', LucideIcons.star),
  WalletIconOption('umbrella', LucideIcons.umbrella),
  WalletIconOption('gem', LucideIcons.gem),
];

final List<WalletColorOption> walletColorOptions = [
  // ── 5 Neo semantic ──
  WalletColorOption('#FFB400', const Color(0xFFFFB400), Colors.black),
  WalletColorOption('#D1001C', const Color(0xFFD1001C), Colors.white),
  WalletColorOption('#00E5FF', const Color(0xFF00E5FF), Colors.black),
  WalletColorOption('#7FBA00', const Color(0xFF7FBA00), Colors.black),
  WalletColorOption('#FD4D4D', const Color(0xFFFD4D4D), Colors.white),
  // ── Extra distinct colors ──
  WalletColorOption('#6366F1', const Color(0xFF6366F1), Colors.white),
  WalletColorOption('#A855F7', const Color(0xFFA855F7), Colors.white),
  WalletColorOption('#EC4899', const Color(0xFFEC4899), Colors.white),
  WalletColorOption('#14B8A6', const Color(0xFF14B8A6), Colors.white),
  WalletColorOption('#0EA5E9', const Color(0xFF0EA5E9), Colors.white),
  WalletColorOption('#F59E0B', const Color(0xFFF59E0B), Colors.black),
  WalletColorOption('#10B981', const Color(0xFF10B981), Colors.white),
  WalletColorOption('#E11D48', const Color(0xFFE11D48), Colors.white),
  WalletColorOption('#84CC16', const Color(0xFF84CC16), Colors.black),
  WalletColorOption('#64748B', const Color(0xFF64748B), Colors.white),
];

IconData walletIconFromName(String name) {
  for (final o in walletIconOptions) {
    if (o.name == name) return o.icon;
  }
  return LucideIcons.wallet;
}

Color walletColorFromHex(String hex) {
  final value = hex.replaceAll('#', '');
  final int? parsed = int.tryParse('FF$value', radix: 16);
  return parsed != null ? Color(parsed) : const Color(0xFFFFB400);
}

Color walletIconColorFromHex(String hex) {
  for (final o in walletColorOptions) {
    if (o.hex.toUpperCase() == hex.toUpperCase()) return o.iconColor;
  }
  final c = walletColorFromHex(hex);
  final brightness = ThemeData.estimateBrightnessForColor(c);
  return brightness == Brightness.dark ? Colors.white : Colors.black;
}
