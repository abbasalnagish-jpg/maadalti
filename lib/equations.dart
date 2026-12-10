import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'chem.dart';
import 'render.dart';

/// كاتب المعادلات: يكتب نصاً عادياً فيظهر بشكل جميل، مع حفظ في بطاقات.
class EquationWriterScreen extends StatefulWidget {
  const EquationWriterScreen({super.key});

  @override
  State<EquationWriterScreen> createState() => _EquationWriterScreenState();
}

class _EquationWriterScreenState extends State<EquationWriterScreen> {
  final TextEditingController _ctrl =
      TextEditingController(text: 'CH3COOH + NaOH -> CH3COONa + H2O');
  List<String> _saved = <String>[];

  static const List<String> _symbols = <String>[
    '->', '+', '=', '^', '_', '(', ')', '*', '/', 'Δ', 'θ', 'π', '√', '°',
  ];

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('saved_equations');
    if (raw != null) {
      List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      setState(() {
        _saved = decoded.map((dynamic e) => e.toString()).toList();
      });
    }
  }

  Future<void> _persist() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_equations', jsonEncode(_saved));
  }

  void _insert(String sym) {
    String text = _ctrl.text;
    TextSelection sel = _ctrl.selection;
    int start = sel.start < 0 ? text.length : sel.start;
    int end = sel.end < 0 ? text.length : sel.end;
    String newText = text.replaceRange(start, end, sym);
    _ctrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + sym.length),
    );
    setState(() {});
  }

  void _save() {
    String eq = _ctrl.text.trim();
    if (eq.isEmpty) return;
    setState(() {
      _saved.remove(eq);
      _saved.insert(0, eq);
    });
    _persist();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('اتحفظت المعادلة')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('كاتب المعادلات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const Text(
            'اكتب المعادلة نص عادي، وهي حتظهر جميلة تحت.\n'
            'مثال: H2SO4 أو F = G*m1*m2/r^2',
          ),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: _ctrl,
              maxLines: 3,
              style: const TextStyle(fontSize: 18),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'CH3COOH + NaOH -> CH3COONa + H2O',
              ),
              onChanged: (String v) {
                setState(() {});
              },
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _symbols.map((String sym) {
              return OutlinedButton(
                onPressed: () => _insert(sym),
                child: Text(sym == '->' ? '⟶' : sym),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Card(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              child: EquationText(text: _ctrl.text, fontSize: 28),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.bookmark_add),
                  label: const Text('حفظ في بطاقاتي'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () {
                  _ctrl.clear();
                  setState(() {});
                },
                icon: const Icon(Icons.clear),
                label: const Text('مسح'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_saved.isNotEmpty)
            const Text(
              'معادلاتي المحفوظة:',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          const SizedBox(height: 8),
          ..._saved.map((String eq) {
            return Card(
              child: ListTile(
                title: EquationText(text: eq, fontSize: 20),
                onTap: () {
                  _ctrl.text = eq;
                  setState(() {});
                },
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    setState(() {
                      _saved.remove(eq);
                    });
                    _persist();
                  },
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}

/// موازنة معادلات الكيمياء تلقائياً.
class BalancerScreen extends StatefulWidget {
  const BalancerScreen({super.key});

  @override
  State<BalancerScreen> createState() => _BalancerScreenState();
}

class _BalancerScreenState extends State<BalancerScreen> {
  final TextEditingController _ctrl =
      TextEditingController(text: 'CH4 + O2 -> CO2 + H2O');
  String? _result;
  String? _error;

  static const List<String> _examples = <String>[
    'H2 + O2 -> H2O',
    'CH4 + O2 -> CO2 + H2O',
    'Ca(OH)2 + HCl -> CaCl2 + H2O',
    'Fe + O2 -> Fe2O3',
    'C2H6 + O2 -> CO2 + H2O',
  ];

  void _balance() {
    setState(() {
      _result = null;
      _error = null;
    });
    try {
      BalanceResult r = balanceEquation(_ctrl.text);
      setState(() {
        _result = r.equationText;
      });
    } on FormatException catch (e) {
      setState(() {
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('موازنة المعادلات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const Text(
            'اكتب المعادلة غير موزونة، والتطبيق يوازنها ليك.\n'
            'استعمل -> بين المتفاعلات والنواتج.',
          ),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: _ctrl,
              style: const TextStyle(fontSize: 18),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'H2 + O2 -> H2O',
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _examples.map((String ex) {
              return ActionChip(
                label: Text(ex),
                onPressed: () {
                  _ctrl.text = ex;
                  _balance();
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _balance,
            icon: const Icon(Icons.balance),
            label: const Text('وازِن'),
          ),
          const SizedBox(height: 20),
          if (_result != null)
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                child: EquationText(text: _result!, fontSize: 28),
              ),
            ),
          if (_error != null)
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// حاسبة الكتلة المولية.
class MolarMassScreen extends StatefulWidget {
  const MolarMassScreen({super.key});

  @override
  State<MolarMassScreen> createState() => _MolarMassScreenState();
}

class _MolarMassScreenState extends State<MolarMassScreen> {
  final TextEditingController _ctrl = TextEditingController(text: 'H2SO4');
  MolarMassResult? _result;
  String? _error;

  void _calculate() {
    setState(() {
      _result = null;
      _error = null;
    });
    try {
      MolarMassResult r = molarMass(_ctrl.text);
      setState(() {
        _result = r;
      });
    } on FormatException catch (e) {
      setState(() {
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الكتلة المولية')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const Text('اكتب صيغة المركب، ويديك كتلته المولية مع التفصيل.'),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: _ctrl,
              style: const TextStyle(fontSize: 20),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Ca(OH)2',
              ),
              onChanged: (String v) {
                setState(() {});
              },
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: EquationText(text: _ctrl.text, fontSize: 26),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.scale),
            label: const Text('احسب'),
          ),
          const SizedBox(height: 20),
          if (_result != null) ...<Widget>[
            ..._result!.lines.map((String line) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(line, style: const TextStyle(fontSize: 18)),
                ),
              );
            }).toList(),
            const Divider(height: 28),
            Text(
              'الكتلة المولية = ${formatNumber(_result!.total)} جم/مول',
              style:
                  const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
          ],
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 16,
              ),
            ),
        ],
      ),
    );
  }
}
