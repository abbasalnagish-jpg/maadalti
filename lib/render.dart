import 'package:flutter/material.dart';

/// يعرض معادلة مكتوبة كنص عادي بشكل جميل:
/// الأرقام بعد الحروف تصبح صغيرة تحت (H2O)، و ^ تصبح أسّاً فوق،
/// و -> تصبح سهماً، و * تصبح ×، و / تصبح ÷.
class EquationText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color? color;

  const EquationText({
    super.key,
    required this.text,
    this.fontSize = 22,
    this.color,
  });

  bool _isDigit(String ch) {
    int c = ch.codeUnitAt(0);
    return c >= 48 && c <= 57;
  }

  bool _isLetter(String ch) {
    int c = ch.codeUnitAt(0);
    bool latin = (c >= 65 && c <= 90) || (c >= 97 && c <= 122);
    bool arabic = c >= 0x0621 && c <= 0x064A;
    return latin || arabic;
  }

  bool _isScriptChar(String ch) {
    return _isDigit(ch) || ch == '+' || ch == '-';
  }

  InlineSpan _script(String s, bool superscript, Color? col) {
    double dy = superscript ? -fontSize * 0.45 : fontSize * 0.16;
    return WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: Transform.translate(
        offset: Offset(0, dy),
        child: Text(
          s,
          style: TextStyle(fontSize: fontSize * 0.68, color: col),
        ),
      ),
    );
  }

  List<InlineSpan> _buildSpans(Color? col) {
    String s = text;
    List<InlineSpan> spans = <InlineSpan>[];
    StringBuffer buf = StringBuffer();
    String prev = '';

    void flush() {
      if (buf.isNotEmpty) {
        spans.add(TextSpan(text: buf.toString()));
        buf.clear();
      }
    }

    int i = 0;
    while (i < s.length) {
      String ch = s[i];

      if (ch == '-' && i + 1 < s.length && s[i + 1] == '>') {
        buf.write(' ⟶ ');
        i += 2;
        prev = '>';
        continue;
      }
      if (ch == '*') {
        buf.write(' × ');
        i++;
        prev = '*';
        continue;
      }
      if (ch == '/') {
        buf.write(' ÷ ');
        i++;
        prev = '/';
        continue;
      }
      if (ch == '^' || ch == '_') {
        bool superscript = ch == '^';
        i++;
        StringBuffer run = StringBuffer();
        if (i < s.length && s[i] == '(') {
          i++;
          while (i < s.length && s[i] != ')') {
            run.write(s[i]);
            i++;
          }
          if (i < s.length) i++;
        } else {
          while (i < s.length && _isScriptChar(s[i])) {
            run.write(s[i]);
            i++;
          }
        }
        flush();
        if (run.isNotEmpty) {
          spans.add(_script(run.toString(), superscript, col));
        }
        prev = 'x';
        continue;
      }
      if (_isDigit(ch)) {
        int j = i;
        while (j < s.length && _isDigit(s[j])) {
          j++;
        }
        String run = s.substring(i, j);
        bool afterLetter =
            prev.isNotEmpty && (_isLetter(prev) || prev == ')');
        if (afterLetter) {
          flush();
          spans.add(_script(run, false, col));
        } else {
          buf.write(run);
        }
        prev = run[run.length - 1];
        i = j;
        continue;
      }

      buf.write(ch);
      if (ch != ' ') {
        prev = ch;
      }
      i++;
    }
    flush();
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    Color? col = color ?? Theme.of(context).textTheme.bodyLarge?.color;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: RichText(
        text: TextSpan(
          style: TextStyle(fontSize: fontSize, color: col, height: 1.5),
          children: _buildSpans(col),
        ),
      ),
    );
  }
}

/// تنسيق الأرقام: الكبيرة جداً والصغيرة جداً بصيغة ×10^
String formatNumber(double v) {
  if (v == 0) return '0';
  double av = v.abs();
  if (av >= 100000 || av < 0.001) {
    int exp = 0;
    double m = v;
    while (m.abs() >= 10) {
      m = m / 10;
      exp++;
    }
    while (m.abs() < 1) {
      m = m * 10;
      exp--;
    }
    return '${_trim(m)}×10^$exp';
  }
  return _trim(v);
}

String _trim(double v) {
  String s = v.toStringAsFixed(4);
  if (s.contains('.')) {
    while (s.endsWith('0')) {
      s = s.substring(0, s.length - 1);
    }
    if (s.endsWith('.')) {
      s = s.substring(0, s.length - 1);
    }
  }
  return s;
}

/// تحويل الأرقام العربية ٠١٢٣ إلى إنجليزية قبل الحساب
String normalizeDigits(String s) {
  const String arabic = '٠١٢٣٤٥٦٧٨٩';
  StringBuffer out = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    int idx = arabic.indexOf(s[i]);
    if (idx >= 0) {
      out.write(idx.toString());
    } else {
      out.write(s[i]);
    }
  }
  return out.toString();
}
