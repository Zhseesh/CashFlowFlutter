import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:material_ui/material_ui.dart';
import '../theme/neo_theme.dart';

class NeoInput extends StatelessWidget {
  final TextEditingController? controller;
  final String? hint;
  final String? label;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final Widget? suffix;
  final int? maxLines;
  final int? minLines;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;
  final bool obscureText;
  final List<TextInputFormatter>? inputFormatters;
  final TextStyle? textStyle;
  final bool isSearch; // <- PARAMETER BARU
  final VoidCallback? onTapOutside;

  const NeoInput({
    super.key,
    this.controller,
    this.hint,
    this.label,
    this.keyboardType,
    this.prefixIcon,
    this.suffix,
    this.maxLines = 1,
    this.minLines,
    this.onChanged,
    this.validator,
    this.obscureText = false,
    this.inputFormatters,
    this.textStyle,
    this.isSearch = false,
    this.onTapOutside,
  });

  @override
  Widget build(BuildContext context) {
    final ink = Neo.ink(context);

    if (isSearch) {
      return Container(
        decoration: BoxDecoration(
          color: Neo.paper(context),
          borderRadius: BorderRadius.circular(NeoRadius.reg),
          border: NeoBorders.reg(ink),
          boxShadow: NeoShadows.sm(ink),
        ),
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          onSubmitted: (v) {},
          onTapOutside: onTapOutside == null ? null : (_) => onTapOutside!(),
          style: NeoText.body(14, weight: FontWeight.w600, color: ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: NeoText.body(14, color: ink.withValues(alpha: 0.4)),
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: ink, size: 20) : null,
            suffixIcon: suffix,
            filled: true,
            fillColor: Colors.transparent,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(label!.toUpperCase(), style: NeoText.label(10, color: ink)),
          ),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          minLines: minLines,                            // ✅ teruskan
          textAlignVertical: TextAlignVertical.top,      // ✅ teks mulai dari atas
          obscureText: obscureText,
          onChanged: onChanged,
          validator: validator,
          onTapOutside: onTapOutside == null ? null : (_) => onTapOutside!(),
          inputFormatters: inputFormatters,
          style: textStyle ?? NeoText.body(14, weight: FontWeight.w600, color: ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: NeoText.body(14, color: ink.withValues(alpha: 0.4)),
            // Ikon rata kiri dan terpusat secara vertikal di dalam field.
            prefixIcon: prefixIcon != null
                ? Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 14, right: 8),
                      child: Icon(prefixIcon, color: ink, size: 20),
                    ),
                  )
                : null,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            suffixIcon: suffix,
            filled: true,
            fillColor: Neo.paper(context),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NeoRadius.reg),
              borderSide: BorderSide(color: ink, width: 3),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NeoRadius.reg),
              borderSide: const BorderSide(color: NeoColors.primary, width: 4),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NeoRadius.reg),
              borderSide: const BorderSide(color: NeoColors.neutral, width: 3),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NeoRadius.reg),
              borderSide: const BorderSide(color: NeoColors.neutral, width: 4),
            ),
            errorStyle: NeoText.body(11, color: NeoColors.neutral),
          ),
        ),
      ],
    );
  }
}