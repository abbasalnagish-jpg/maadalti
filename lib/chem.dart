/// أدوات الكيمياء: تحليل الصيغ، الكتلة المولية، موازنة المعادلات.

const Map<String, double> atomicMasses = <String, double>{
  'H': 1, 'He': 4, 'Li': 7, 'Be': 9, 'B': 11, 'C': 12, 'N': 14, 'O': 16,
  'F': 19, 'Ne': 20, 'Na': 23, 'Mg': 24, 'Al': 27, 'Si': 28, 'P': 31,
  'S': 32, 'Cl': 35.5, 'Ar': 40, 'K': 39, 'Ca': 40, 'Cr': 52, 'Mn': 55,
  'Fe': 56, 'Co': 59, 'Ni': 59, 'Cu': 64, 'Zn': 65, 'As': 75, 'Se': 79,
  'Br': 80, 'Sr': 88, 'Ag': 108, 'Cd': 112, 'Sn': 119, 'Sb': 122,
  'I': 127, 'Ba': 137, 'W': 184, 'Pt': 195, 'Au': 197, 'Hg': 201,
  'Pb': 207, 'U': 238, 'Ti': 48, 'V': 51,
};

/// يحلّل صيغة كيميائية مثل Ca(OH)2 ويرجع خريطة: رمز العنصر ← عدد الذرات.
/// يرمي FormatException برسالة عربية عند الخطأ.
Map<String, int> parseFormula(String formula) {
  String s = formula.replaceAll(' ', '');
  if (s.isEmpty) {
    throw const FormatException('اكتب الصيغة أولاً');
  }
  _FormulaParser parser = _FormulaParser(s);
  Map<String, int> result = parser.parseGroup(false);
  if (!parser.atEnd) {
    throw const FormatException('الصيغة فيها حرف غير مفهوم');
  }
  if (result.isEmpty) {
    throw const FormatException('الصيغة غير صحيحة');
  }
  return result;
}

class _FormulaParser {
  final String s;
  int i = 0;

  _FormulaParser(this.s);

  bool get atEnd => i >= s.length;

  bool _isUpper(String ch) {
    int c = ch.codeUnitAt(0);
    return c >= 65 && c <= 90;
  }

  bool _isLower(String ch) {
    int c = ch.codeUnitAt(0);
    return c >= 97 && c <= 122;
  }

  bool _isDigit(String ch) {
    int c = ch.codeUnitAt(0);
    return c >= 48 && c <= 57;
  }

  int _readNumber() {
    int start = i;
    while (i < s.length && _isDigit(s[i])) {
      i++;
    }
    if (start == i) return 1;
    return int.parse(s.substring(start, i));
  }

  Map<String, int> parseGroup(bool inParen) {
    Map<String, int> counts = <String, int>{};
    while (i < s.length) {
      String ch = s[i];
      if (ch == ')') {
        if (!inParen) {
          throw const FormatException('قوس إغلاق بدون قوس فتح');
        }
        return counts;
      }
      if (ch == '(') {
        i++;
        Map<String, int> inner = parseGroup(true);
        if (i >= s.length || s[i] != ')') {
          throw const FormatException('قوس فتح بدون قوس إغلاق');
        }
        i++;
        int mult = _readNumber();
        inner.forEach((String el, int n) {
          counts[el] = (counts[el] ?? 0) + n * mult;
        });
        continue;
      }
      if (_isUpper(ch)) {
        String el = ch;
        i++;
        if (i < s.length && _isLower(s[i])) {
          el = el + s[i];
          i++;
        }
        int n = _readNumber();
        counts[el] = (counts[el] ?? 0) + n;
        continue;
      }
      throw FormatException('حرف غير متوقع في الصيغة: $ch');
    }
    if (inParen) {
      throw const FormatException('قوس فتح بدون قوس إغلاق');
    }
    return counts;
  }
}

/// الكتلة المولية لصيغة، مع تفصيل كل عنصر.
class MolarMassResult {
  final double total;
  final List<String> lines;
  MolarMassResult(this.total, this.lines);
}

MolarMassResult molarMass(String formula) {
  Map<String, int> counts = parseFormula(formula);
  double total = 0;
  List<String> lines = <String>[];
  counts.forEach((String el, int n) {
    double? mass = atomicMasses[el];
    if (mass == null) {
      throw FormatException('عنصر غير معروف عندي: $el');
    }
    double sub = mass * n;
    total += sub;
    String massText =
        mass == mass.roundToDouble() ? mass.toInt().toString() : '$mass';
    String subText =
        sub == sub.roundToDouble() ? sub.toInt().toString() : '$sub';
    lines.add('$el: $n × $massText = $subText');
  });
  return MolarMassResult(total, lines);
}

/// نتيجة موازنة معادلة.
class BalanceResult {
  final List<int> coefficients;
  final List<String> species;
  final int reactantCount;
  BalanceResult(this.coefficients, this.species, this.reactantCount);

  String get equationText {
    List<String> left = <String>[];
    List<String> right = <String>[];
    for (int i = 0; i < species.length; i++) {
      int c = coefficients[i];
      String part = c == 1 ? species[i] : '$c${species[i]}';
      if (i < reactantCount) {
        left.add(part);
      } else {
        right.add(part);
      }
    }
    return '${left.join(' + ')} -> ${right.join(' + ')}';
  }
}

int _gcd(int a, int b) {
  a = a.abs();
  b = b.abs();
  while (b != 0) {
    int t = a % b;
    a = b;
    b = t;
  }
  return a == 0 ? 1 : a;
}

/// يوازن معادلة مثل: H2 + O2 -> H2O
/// يرمي FormatException برسالة عربية إذا تعذّرت الموازنة.
BalanceResult balanceEquation(String input) {
  String s = input.replaceAll('⟶', '->').replaceAll('→', '->');
  List<String> sides;
  if (s.contains('->')) {
    sides = s.split('->');
  } else if (s.contains('=')) {
    sides = s.split('=');
  } else {
    throw const FormatException('اكتب السهم -> بين المتفاعلات والنواتج');
  }
  if (sides.length != 2) {
    throw const FormatException('المعادلة لازم يكون فيها طرفان بس');
  }

  List<String> reactants = _splitSpecies(sides[0]);
  List<String> products = _splitSpecies(sides[1]);
  if (reactants.isEmpty || products.isEmpty) {
    throw const FormatException('المعادلة ناقصة: في طرف فاضي');
  }
  List<String> species = <String>[];
  species.addAll(reactants);
  species.addAll(products);
  int n = species.length;

  List<Map<String, int>> parsed = <Map<String, int>>[];
  List<String> elements = <String>[];
  for (String sp in species) {
    Map<String, int> counts = parseFormula(sp);
    parsed.add(counts);
    for (String el in counts.keys) {
      if (!elements.contains(el)) {
        elements.add(el);
      }
    }
  }
  int m = elements.length;

  // مصفوفة: صف لكل عنصر، عمود لكل مركب. المتفاعلات موجبة والنواتج سالبة.
  List<List<double>> a = <List<double>>[];
  for (int r = 0; r < m; r++) {
    List<double> row = <double>[];
    for (int c = 0; c < n; c++) {
      int count = parsed[c][elements[r]] ?? 0;
      double sign = c < reactants.length ? 1.0 : -1.0;
      row.add(sign * count);
    }
    a.add(row);
  }

  // اختزال غاوس-جوردان
  List<int> pivotCols = <int>[];
  int row = 0;
  for (int col = 0; col < n && row < m; col++) {
    int pivot = -1;
    double best = 1e-9;
    for (int r = row; r < m; r++) {
      if (a[r][col].abs() > best) {
        best = a[r][col].abs();
        pivot = r;
      }
    }
    if (pivot == -1) continue;
    List<double> tmp = a[row];
    a[row] = a[pivot];
    a[pivot] = tmp;
    double div = a[row][col];
    for (int c = 0; c < n; c++) {
      a[row][c] = a[row][c] / div;
    }
    for (int r = 0; r < m; r++) {
      if (r != row && a[r][col].abs() > 1e-9) {
        double factor = a[r][col];
        for (int c = 0; c < n; c++) {
          a[r][c] = a[r][c] - factor * a[row][c];
        }
      }
    }
    pivotCols.add(col);
    row++;
  }

  List<int> freeCols = <int>[];
  for (int c = 0; c < n; c++) {
    if (!pivotCols.contains(c)) {
      freeCols.add(c);
    }
  }
  if (freeCols.length != 1) {
    throw const FormatException(
        'المعادلة دي ما بتتوازن بطريقة واحدة واضحة، راجع الصيغ');
  }

  int free = freeCols[0];
  List<double> x = List<double>.filled(n, 0);
  x[free] = 1;
  for (int r = 0; r < pivotCols.length; r++) {
    int col = pivotCols[r];
    x[col] = -a[r][free];
  }

  for (double v in x) {
    if (v <= 1e-9) {
      throw const FormatException(
          'المعادلة دي ما بتتوازن، راجع المتفاعلات والنواتج');
    }
  }

  // تحويل الحل إلى أعداد صحيحة صغيرة
  List<int>? coeffs;
  for (int k = 1; k <= 200; k++) {
    bool ok = true;
    List<int> cand = <int>[];
    for (double v in x) {
      double scaled = v * k;
      int rounded = scaled.round();
      if ((scaled - rounded).abs() > 1e-6 || rounded <= 0) {
        ok = false;
        break;
      }
      cand.add(rounded);
    }
    if (ok) {
      coeffs = cand;
      break;
    }
  }
  if (coeffs == null) {
    throw const FormatException('تعذّرت موازنة المعادلة بأعداد صحيحة');
  }

  int g = coeffs[0];
  for (int c in coeffs) {
    g = _gcd(g, c);
  }
  List<int> result = <int>[];
  for (int c in coeffs) {
    result.add(c ~/ g);
  }
  return BalanceResult(result, species, reactants.length);
}

List<String> _splitSpecies(String side) {
  List<String> out = <String>[];
  for (String part in side.split('+')) {
    String sp = part.trim().replaceAll(' ', '');
    // إزالة معامل مكتوب في البداية إن وجد
    int i = 0;
    while (i < sp.length) {
      int c = sp.codeUnitAt(i);
      if (c >= 48 && c <= 57) {
        i++;
      } else {
        break;
      }
    }
    if (i > 0) {
      sp = sp.substring(i);
    }
    if (sp.isNotEmpty) {
      out.add(sp);
    }
  }
  return out;
}
