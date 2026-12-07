import 'package:flutter/services.dart';

/// Formata automaticamente a duração de jogo conforme os dígitos informados:
/// - 1–2 dígitos: `M` / `MM` (ex: `23`)
/// - 3 dígitos: `M:SS` (ex: `5:30`)
/// - 4 dígitos: `MM:SS` (ex: `23:24`)
/// - 5 dígitos: `H:MM:SS` (ex: `1:23:24`, máx. `9:59:59`)
class GameDurationInputFormatter extends TextInputFormatter {
  const GameDurationInputFormatter();

  static const int maxDigits = 5;
  static final RegExp _nonDigits = RegExp(r'\D');

  static String formatDigits(String digits) {
    final clean = digits.replaceAll(_nonDigits, '');
    final clamped =
        clean.length > maxDigits ? clean.substring(0, maxDigits) : clean;
    switch (clamped.length) {
      case 0:
        return '';
      case 1:
      case 2:
        return clamped;
      case 3:
        return '${clamped[0]}:${clamped.substring(1)}';
      case 4:
        return '${clamped.substring(0, 2)}:${clamped.substring(2)}';
      default:
        return '${clamped[0]}:${clamped.substring(1, 3)}:${clamped.substring(3)}';
    }
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final oldDigits = oldValue.text.replaceAll(_nonDigits, '');
    final rawNewDigits = newValue.text.replaceAll(_nonDigits, '');

    final selectionEnd = newValue.selection.end;
    var digitsBeforeCursor = selectionEnd >= 0
        ? _countDigitsBefore(newValue.text, selectionEnd)
        : rawNewDigits.length;

    var digits = rawNewDigits;

    // Quando o usuário apaga diretamente um `:` via backspace, remove o dígito anterior.
    final isSingleCharDeletion = oldValue.selection.isCollapsed &&
        newValue.selection.isCollapsed &&
        newValue.text.length == oldValue.text.length - 1 &&
        rawNewDigits == oldDigits;
    if (isSingleCharDeletion) {
      final removedIndex = newValue.selection.baseOffset;
      if (removedIndex >= 0 &&
          removedIndex < oldValue.text.length &&
          oldValue.text[removedIndex] == ':' &&
          digitsBeforeCursor > 0) {
        final deletePos = digitsBeforeCursor - 1;
        digits =
            digits.substring(0, deletePos) + digits.substring(deletePos + 1);
        digitsBeforeCursor = deletePos;
      }
    }

    if (digits.length > maxDigits) {
      if (oldDigits.length >= maxDigits) {
        return oldValue;
      }
      digits = digits.substring(0, maxDigits);
      if (digitsBeforeCursor > maxDigits) {
        digitsBeforeCursor = maxDigits;
      }
    }

    final formatted = formatDigits(digits);
    final cursorOffset = selectionEnd < 0
        ? formatted.length
        : _offsetForDigitCount(formatted, digitsBeforeCursor);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }

  static int _countDigitsBefore(String text, int offset) {
    final limit = offset.clamp(0, text.length);
    var count = 0;
    for (var i = 0; i < limit; i++) {
      final code = text.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        count++;
      }
    }
    return count;
  }

  static int _offsetForDigitCount(String formatted, int digitCount) {
    if (digitCount <= 0) return 0;
    var seen = 0;
    for (var i = 0; i < formatted.length; i++) {
      final code = formatted.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        seen++;
        if (seen == digitCount) {
          return i + 1;
        }
      }
    }
    return formatted.length;
  }
}
