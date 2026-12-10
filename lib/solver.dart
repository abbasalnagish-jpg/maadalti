import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'render.dart';

class LawVariable {
  final String key;
  final String label;
  final String unit;
  const LawVariable(this.key, this.label, this.unit);
}

class LawDef {
  final String id;
  final String name;
  final String formula;
  final List<LawVariable> variables;
  const LawDef(this.id, this.name, this.formula, this.variables);
}

const double _gConst = 6.67e-11;
const double _earthG = 9.8;

const List<LawDef> _laws = <LawDef>[
  LawDef('gravity', 'قانون التثاقل الكوني', 'ق = جـ × ك1 × ك2 / ف^2',
      <LawVariable>[
        LawVariable('F', 'ق — قوة التجاذب', 'نيوتن'),
        LawVariable('m1', 'ك1 — الكتلة الأولى', 'كجم'),
        LawVariable('m2', 'ك2 — الكتلة الثانية', 'كجم'),
        LawVariable('r', 'ف — المسافة بينهما', 'متر'),
      ]),
  LawDef('weight', 'الثقل', 'ث = ك × د', <LawVariable>[
    LawVariable('W', 'ث — الثقل', 'نيوتن'),
    LawVariable('m', 'ك — الكتلة', 'كجم'),
  ]),
  LawDef('potential', 'طاقة الوضع التثاقلية', 'ط = ك × د × ع',
      <LawVariable>[
        LawVariable('U', 'ط — طاقة الوضع', 'جول'),
        LawVariable('m', 'ك — الكتلة', 'كجم'),
        LawVariable('h', 'ع — الارتفاع', 'متر'),
      ]),
  LawDef('field', 'شدة المجال التثاقلي', 'ش = ق / ك', <LawVariable>[
    LawVariable('E', 'ش — شدة المجال', 'نيوتن/كجم'),
    LawVariable('F', 'ق — القوة', 'نيوتن'),
    LawVariable('m', 'ك — الكتلة', 'كجم'),
  ]),
  LawDef('ohm', 'قانون أوم', 'ج = ت × م', <LawVariable>[
    LawVariable('V', 'ج — فرق الجهد', 'فولت'),
    LawVariable('I', 'ت — شدة التيار', 'أمبير'),
    LawVariable('R', 'م — المقاومة', 'أوم'),
  ]),
  LawDef('power', 'القدرة الكهربية', 'قد = ج × ت', <LawVariable>[
    LawVariable('P', 'قد — القدرة', 'واط'),
    LawVariable('V', 'ج — فرق الجهد', 'فولت'),
    LawVariable('I', 'ت — شدة التيار', 'أمبير'),
  ]),
  LawDef('wave', 'سرعة الموجة', 'س = ذ × ل', <LawVariable>[
    LawVariable('v', 'س — سرعة الموجة', 'م/ث'),
    LawVariable('f', 'ذ — التردد', 'هرتز'),
    LawVariable('l', 'ل — طول الموجة', 'متر'),
  ]),
  LawDef('centripetal', 'العجلة المركزية', 'عج = س^2 / نق',
      <LawVariable>[
        LawVariable('a', 'عج — العجلة المركزية', 'م/ث²'),
        LawVariable('v', 'س — السرعة الخطية', 'م/ث'),
        LawVariable('r', 'نق — نصف القطر', 'متر'),
      ]),
];

/// يحسب المجهول ويرجع سطر التعويض.
/// القيم المعروفة في values، والمجهول هو unknownKey.
double _solveValue(
    String lawId, String unknownKey, Map<String, double> v) {
  double g(String k) => v[k]!;
  switch (lawId) {
    case 'gravity':
      if (unknownKey == 'F') return _gConst * g('m1') * g('m2') / (g('r') * g('r'));
      if (unknownKey == 'm1') return g('F') * g('r') * g('r') / (_gConst * g('m2'));
      if (unknownKey == 'm2') return g('F') * g('r') * g('r') / (_gConst * g('m1'));
      return math.sqrt(_gConst * g('m1') * g('m2') / g('F'));
    case 'weight':
      if (unknownKey == 'W') return g('m') * _earthG;
      return g('W') / _earthG;
    case 'potential':
      if (unknownKey == 'U') return g('m') * _earthG * g('h');
      if (unknownKey == 'm') return g('U') / (_earthG * g('h'));
      return g('U') / (g('m') * _earthG);
    case 'field':
      if (unknownKey == 'E') return g('F') / g('m');
      if (unknownKey == 'F') return g('E') * g('m');
      return g('F') / g('E');
    case 'ohm':
      if (unknownKey == 'V') return g('I') * g('R');
      if (unknownKey == 'I') return g('V') / g('R');
      return g('V') / g('I');
    case 'power':
      if (unknownKey == 'P') return g('V') * g('I');
      if (unknownKey == 'V') return g('P') / g('I');
      return g('P') / g('V');
    case 'wave':
      if (unknownKey == 'v') return g('f') * g('l');
      if (unknownKey == 'f') return g('v') / g('l');
      return g('v') / g('f');
    case 'centripetal':
      if (unknownKey == 'a') return g('v') * g('v') / g('r');
      if (unknownKey == 'v') return math.sqrt(g('a') * g('r'));
      return g('v') * g('v') / g('a');
  }
  return 0;
}

String _substitution(
    String lawId, String unknownKey, Map<String, double> v) {
  String n(String k) => formatNumber(v[k]!);
  switch (lawId) {
    case 'gravity':
      if (unknownKey == 'F') {
        return 'ق = 6.67×10^-11 × ${n('m1')} × ${n('m2')} / ${n('r')}^2';
      }
      if (unknownKey == 'r') {
        return 'ف = √(6.67×10^-11 × ${n('m1')} × ${n('m2')} / ${n('F')})';
      }
      String other = unknownKey == 'm1' ? 'm2' : 'm1';
      String sym = unknownKey == 'm1' ? 'ك1' : 'ك2';
      return '$sym = ${n('F')} × ${n('r')}^2 / (6.67×10^-11 × ${n(other)})';
    case 'weight':
      if (unknownKey == 'W') return 'ث = ${n('m')} × 9.8';
      return 'ك = ${n('W')} / 9.8';
    case 'potential':
      if (unknownKey == 'U') return 'ط = ${n('m')} × 9.8 × ${n('h')}';
      if (unknownKey == 'm') return 'ك = ${n('U')} / (9.8 × ${n('h')})';
      return 'ع = ${n('U')} / (${n('m')} × 9.8)';
    case 'field':
      if (unknownKey == 'E') return 'ش = ${n('F')} / ${n('m')}';
      if (unknownKey == 'F') return 'ق = ${n('E')} × ${n('m')}';
      return 'ك = ${n('F')} / ${n('E')}';
    case 'ohm':
      if (unknownKey == 'V') return 'ج = ${n('I')} × ${n('R')}';
      if (unknownKey == 'I') return 'ت = ${n('V')} / ${n('R')}';
      return 'م = ${n('V')} / ${n('I')}';
    case 'power':
      if (unknownKey == 'P') return 'قد = ${n('V')} × ${n('I')}';
      if (unknownKey == 'V') return 'ج = ${n('P')} / ${n('I')}';
      return 'ت = ${n('P')} / ${n('V')}';
    case 'wave':
      if (unknownKey == 'v') return 'س = ${n('f')} × ${n('l')}';
      if (unknownKey == 'f') return 'ذ = ${n('v')} / ${n('l')}';
      return 'ل = ${n('v')} / ${n('f')}';
    case 'centripetal':
      if (unknownKey == 'a') return 'عج = ${n('v')}^2 / ${n('r')}';
      if (unknownKey == 'v') return 'س = √(${n('a')} × ${n('r')})';
      return 'نق = ${n('v')}^2 / ${n('a')}';
  }
  return '';
}

/// حلّال مسائل الفيزياء بطريقة الخطوات الأربع.
class SolverScreen extends StatefulWidget {
  const SolverScreen({super.key});

  @override
  State<SolverScreen> createState() => _SolverScreenState();
}

class _SolverScreenState extends State<SolverScreen> {
  LawDef _law = _laws[0];
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  List<String>? _steps;
  String? _error;

  TextEditingController _controllerFor(String key) {
    TextEditingController? c = _controllers[key];
    if (c == null) {
      c = TextEditingController();
      _controllers[key] = c;
    }
    return c;
  }

  void _calculate() {
    Map<String, double> values = <String, double>{};
    LawVariable? unknown;
    for (LawVariable variable in _law.variables) {
      String text = normalizeDigits(_controllerFor(variable.key).text.trim());
      if (text.isEmpty) {
        if (unknown != null) {
          setState(() {
            _steps = null;
            _error = 'خلي خانة واحدة بس فاضية، هي المجهول الداير تحسبه';
          });
          return;
        }
        unknown = variable;
      } else {
        double? parsed = double.tryParse(text.replaceAll(',', '.'));
        if (parsed == null) {
          setState(() {
            _steps = null;
            _error = 'القيمة في خانة «${variable.label}» ما رقم صحيح';
          });
          return;
        }
        values[variable.key] = parsed;
      }
    }
    if (unknown == null) {
      setState(() {
        _steps = null;
        _error = 'خلي خانة المجهول فاضية عشان أحسبها ليك';
      });
      return;
    }
    LawVariable target = unknown;
    double result;
    try {
      result = _solveValue(_law.id, target.key, values);
    } catch (e) {
      setState(() {
        _steps = null;
        _error = 'الحساب ما نفع، راجع القيم (يمكن في قسمة على صفر)';
      });
      return;
    }
    if (result.isNaN || result.isInfinite) {
      setState(() {
        _steps = null;
        _error = 'الحساب ما نفع، راجع القيم (يمكن في قسمة على صفر)';
      });
      return;
    }

    List<String> given = <String>[];
    for (LawVariable variable in _law.variables) {
      if (variable.key != target.key) {
        given.add(
            '${variable.label} = ${formatNumber(values[variable.key]!)} ${variable.unit}');
      }
    }
    if (_law.id == 'gravity') {
      given.add('جـ = 6.67×10^-11');
    }
    if (_law.id == 'weight' || _law.id == 'potential') {
      given.add('د = 9.8 م/ث²');
    }

    setState(() {
      _error = null;
      _steps = <String>[
        '١- المعطيات:\n${given.join('\n')}',
        '٢- المطلوب:\n${target.label} (${target.unit})',
        '٣- القانون:\n${_law.formula}',
        '٤- التعويض والحساب:\n${_substitution(_law.id, target.key, values)}',
        'الناتج = ${formatNumber(result)} ${target.unit}',
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حلّال المسائل')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const Text(
            'اختار القانون، اكتب القيم المعروفة، '
            'وخلي خانة المجهول فاضية.',
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<LawDef>(
            value: _law,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'القانون',
            ),
            items: _laws.map((LawDef law) {
              return DropdownMenuItem<LawDef>(
                value: law,
                child: Text(law.name),
              );
            }).toList(),
            onChanged: (LawDef? law) {
              if (law != null) {
                setState(() {
                  _law = law;
                  _steps = null;
                  _error = null;
                });
              }
            },
          ),
          const SizedBox(height: 12),
          Card(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: EquationText(text: _law.formula, fontSize: 26),
            ),
          ),
          const SizedBox(height: 12),
          ..._law.variables.map((LawVariable variable) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: _controllerFor(variable.key),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: '${variable.label} (${variable.unit})',
                  hintText: 'فاضية لو هي المجهول',
                ),
              ),
            );
          }).toList(),
          FilledButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.calculate),
            label: const Text('احسب'),
          ),
          const SizedBox(height: 20),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 16,
              ),
            ),
          if (_steps != null)
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _steps!.map((String step) {
                    bool isResult = step.startsWith('الناتج');
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        step,
                        style: TextStyle(
                          fontSize: isResult ? 20 : 16,
                          fontWeight:
                              isResult ? FontWeight.bold : FontWeight.normal,
                          height: 1.6,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
