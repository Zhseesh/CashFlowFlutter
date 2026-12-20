import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

// Format standar dengan IDR (format Indonesia: 1.000.000,00)
final _currency = NumberFormat.currency(locale: 'id_ID', symbol: 'IDR ', decimalDigits: 2);
// Format pendek tanpa IDR (khusus untuk widget mini)
final _currencyShort = NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 2);
final _date = DateFormat('dd MMM yyyy', 'id_ID');

String formatCurrency(num v) => _currency.format(v);
String formatCurrencyShort(num v) => _currencyShort.format(v).trim();
String formatDate(DateTime d) => _date.format(d);

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue;

    final raw = newValue.text;
    final cursorPos = newValue.selection.baseOffset;

    // 1. Deteksi apakah user baru saja mengetik pemisah
    bool justTypedSeparator = false;
    if (cursorPos > 0 && cursorPos <= raw.length) {
      final charBefore = raw.substring(cursorPos - 1, cursorPos);
      if (charBefore == ',' || charBefore == '.') {
        justTypedSeparator = true;
      }
    }

    // 2. Tentukan posisi pemisah desimal
    //    - Koma = standar Indonesia (prioritas utama)
    //    - Titik hanya dianggap desimal jika user baru mengetiknya di akhir
    //      (keyboard tertentu memakai `.` untuk tombol decimal)
    int decimalIdx = raw.indexOf(',');
    if (decimalIdx == -1 &&
        justTypedSeparator &&
        raw.substring(cursorPos - 1, cursorPos) == '.' &&
        cursorPos == raw.length) {
      decimalIdx = cursorPos - 1;
    }

    String intPart;
    String decPart = '';
    bool hasDecimal = false;

    if (decimalIdx != -1) {
      hasDecimal = true;
      intPart = raw.substring(0, decimalIdx);
      decPart = raw.substring(decimalIdx + 1);
    } else {
      intPart = raw;
    }

    // 3. Bersihkan kedua bagian
    intPart = intPart.replaceAll(RegExp(r'[^0-9]'), '');

    decPart = decPart.replaceAll(RegExp(r'[^0-9]'), '');
    if (decPart.length > 2) {
      decPart = decPart.substring(0, 2);
    }

    // 4. Format integer dengan pemisah ribuan id_ID
    String formattedInt = '';
    if (intPart.isNotEmpty) {
      try {
        formattedInt =
            NumberFormat.decimalPattern('id_ID').format(int.parse(intPart));
      } catch (e) {
        formattedInt = intPart;
      }
    } else if (hasDecimal) {
      // User mulai dengan koma → prepend "0" supaya tidak tampil ",5"
      formattedInt = '0';
    }

    // 5. Gabungkan
    String formattedText = formattedInt;
    if (hasDecimal) {
      formattedText = '$formattedText,$decPart';
    }

    // 6. Hitung posisi cursor baru
    int newCursorPos;

    if (hasDecimal && cursorPos > decimalIdx) {
      // Cursor di bagian desimal
      int decDigitsBefore = 0;
      for (int i = decimalIdx + 1; i < cursorPos && i < raw.length; i++) {
        if (RegExp(r'[0-9]').hasMatch(raw[i])) decDigitsBefore++;
      }
      final newDecIdx = formattedText.indexOf(',');
      newCursorPos = newDecIdx + 1 + decDigitsBefore;
      if (newCursorPos > formattedText.length) {
        newCursorPos = formattedText.length;
      }
    } else {
      // Cursor di bagian integer
      int intDigitsBefore = 0;
      for (int i = 0; i < cursorPos && i < raw.length; i++) {
        if (i == decimalIdx) break;
        if (RegExp(r'[0-9]').hasMatch(raw[i])) intDigitsBefore++;
      }

      if (intDigitsBefore == 0) {
        newCursorPos = 0;
      } else if (intDigitsBefore >= intPart.length) {
        // Cursor di akhir integer
        final newDecIdx = formattedText.indexOf(',');
        newCursorPos = newDecIdx != -1 ? newDecIdx : formattedText.length;
      } else {
        // Cursor di tengah integer
        int count = 0;
        newCursorPos = formattedInt.length;
        for (int i = 0; i < formattedInt.length; i++) {
          if (RegExp(r'[0-9]').hasMatch(formattedInt[i])) {
            count++;
            if (count == intDigitsBefore) {
              newCursorPos = i + 1;
              break;
            }
          }
        }
      }
    }

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: newCursorPos),
    );
  }
}