import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'render.dart';

// ---------------------------------------------------------------------------
// الجدول الدوري
// ---------------------------------------------------------------------------

class ElementInfo {
  final int number;
  final String symbol;
  final String arabicName;
  final double mass;
  final String type;
  const ElementInfo(
      this.number, this.symbol, this.arabicName, this.mass, this.type);
}

const List<ElementInfo> _elements = <ElementInfo>[
  ElementInfo(1, 'H', 'هيدروجين', 1, 'لا فلز'),
  ElementInfo(2, 'He', 'هيليوم', 4, 'غاز نبيل'),
  ElementInfo(3, 'Li', 'ليثيوم', 7, 'فلز قلوي'),
  ElementInfo(4, 'Be', 'بيريليوم', 9, 'فلز قلوي ترابي'),
  ElementInfo(5, 'B', 'بورون', 11, 'شبه فلز'),
  ElementInfo(6, 'C', 'كربون', 12, 'لا فلز'),
  ElementInfo(7, 'N', 'نيتروجين', 14, 'لا فلز'),
  ElementInfo(8, 'O', 'أكسجين', 16, 'لا فلز'),
  ElementInfo(9, 'F', 'فلور', 19, 'هالوجين'),
  ElementInfo(10, 'Ne', 'نيون', 20, 'غاز نبيل'),
  ElementInfo(11, 'Na', 'صوديوم', 23, 'فلز قلوي'),
  ElementInfo(12, 'Mg', 'مغنيسيوم', 24, 'فلز قلوي ترابي'),
  ElementInfo(13, 'Al', 'ألومنيوم', 27, 'فلز'),
  ElementInfo(14, 'Si', 'سيليكون', 28, 'شبه فلز'),
  ElementInfo(15, 'P', 'فوسفور', 31, 'لا فلز'),
  ElementInfo(16, 'S', 'كبريت', 32, 'لا فلز'),
  ElementInfo(17, 'Cl', 'كلور', 35.5, 'هالوجين'),
  ElementInfo(18, 'Ar', 'أرجون', 40, 'غاز نبيل'),
  ElementInfo(19, 'K', 'بوتاسيوم', 39, 'فلز قلوي'),
  ElementInfo(20, 'Ca', 'كالسيوم', 40, 'فلز قلوي ترابي'),
  ElementInfo(21, 'Sc', 'سكانديوم', 45, 'فلز انتقالي'),
  ElementInfo(22, 'Ti', 'تيتانيوم', 48, 'فلز انتقالي'),
  ElementInfo(23, 'V', 'فاناديوم', 51, 'فلز انتقالي'),
  ElementInfo(24, 'Cr', 'كروم', 52, 'فلز انتقالي'),
  ElementInfo(25, 'Mn', 'منجنيز', 55, 'فلز انتقالي'),
  ElementInfo(26, 'Fe', 'حديد', 56, 'فلز انتقالي'),
  ElementInfo(27, 'Co', 'كوبالت', 59, 'فلز انتقالي'),
  ElementInfo(28, 'Ni', 'نيكل', 59, 'فلز انتقالي'),
  ElementInfo(29, 'Cu', 'نحاس', 64, 'فلز انتقالي'),
  ElementInfo(30, 'Zn', 'خارصين', 65, 'فلز انتقالي'),
  ElementInfo(31, 'Ga', 'جاليوم', 70, 'فلز'),
  ElementInfo(32, 'Ge', 'جرمانيوم', 73, 'شبه فلز'),
  ElementInfo(33, 'As', 'زرنيخ', 75, 'شبه فلز'),
  ElementInfo(34, 'Se', 'سيلينيوم', 79, 'لا فلز'),
  ElementInfo(35, 'Br', 'بروم', 80, 'هالوجين'),
  ElementInfo(36, 'Kr', 'كريبتون', 84, 'غاز نبيل'),
];

Color _typeColor(String type) {
  switch (type) {
    case 'فلز قلوي':
      return Colors.red.shade200;
    case 'فلز قلوي ترابي':
      return Colors.orange.shade200;
    case 'فلز انتقالي':
      return Colors.amber.shade200;
    case 'فلز':
      return Colors.yellow.shade200;
    case 'شبه فلز':
      return Colors.teal.shade200;
    case 'لا فلز':
      return Colors.green.shade200;
    case 'هالوجين':
      return Colors.purple.shade200;
    case 'غاز نبيل':
      return Colors.blue.shade200;
  }
  return Colors.grey.shade200;
}

class PeriodicTableScreen extends StatelessWidget {
  const PeriodicTableScreen({super.key});

  void _showDetails(BuildContext context, ElementInfo e) {
    String massText =
        e.mass == e.mass.roundToDouble() ? e.mass.toInt().toString() : '${e.mass}';
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: Text('${e.arabicName} (${e.symbol})'),
          content: Text(
            'العدد الذري: ${e.number}\n'
            'الكتلة الذرية: $massText\n'
            'النوع: ${e.type}',
            style: const TextStyle(fontSize: 17, height: 1.8),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('تمام'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الجدول الدوري')),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
        ),
        itemCount: _elements.length,
        itemBuilder: (BuildContext context, int index) {
          ElementInfo e = _elements[index];
          return InkWell(
            onTap: () => _showDetails(context, e),
            child: Container(
              decoration: BoxDecoration(
                color: _typeColor(e.type),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text('${e.number}',
                      style: const TextStyle(
                          fontSize: 10, color: Colors.black54)),
                  Text(
                    e.symbol,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(e.arabicName,
                      style: const TextStyle(
                          fontSize: 9, color: Colors.black54)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// محول الوحدات
// ---------------------------------------------------------------------------

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  static const Map<String, Map<String, double>> _categories =
      <String, Map<String, double>>{
    'طول': <String, double>{'متر': 1, 'سم': 0.01, 'مم': 0.001, 'كم': 1000},
    'كتلة': <String, double>{'كجم': 1, 'جرام': 0.001, 'طن': 1000},
    'زمن': <String, double>{'ثانية': 1, 'دقيقة': 60, 'ساعة': 3600},
    'طاقة': <String, double>{'جول': 1, 'كيلوجول': 1000},
    'ضغط': <String, double>{'باسكال': 1, 'ضغط جوي': 101325},
    'سرعة': <String, double>{'م/ث': 1, 'كم/ساعة': 1000 / 3600},
  };

  String _category = 'طول';
  String _from = 'متر';
  String _to = 'سم';
  final TextEditingController _ctrl = TextEditingController(text: '1');

  double? get _result {
    double? value = double.tryParse(normalizeDigits(_ctrl.text.trim()));
    if (value == null) return null;
    Map<String, double> units = _categories[_category]!;
    return value * units[_from]! / units[_to]!;
  }

  @override
  Widget build(BuildContext context) {
    List<String> units = _categories[_category]!.keys.toList();
    double? result = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('محول الوحدات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Wrap(
            spacing: 8,
            children: _categories.keys.map((String cat) {
              return ChoiceChip(
                label: Text(cat),
                selected: _category == cat,
                onSelected: (bool selected) {
                  if (selected) {
                    setState(() {
                      _category = cat;
                      List<String> u = _categories[cat]!.keys.toList();
                      _from = u[0];
                      _to = u.length > 1 ? u[1] : u[0];
                    });
                  }
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _ctrl,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(fontSize: 22),
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'القيمة',
            ),
            onChanged: (String v) {
              setState(() {});
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _from,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'من',
                  ),
                  items: units.map((String u) {
                    return DropdownMenuItem<String>(
                        value: u, child: Text(u));
                  }).toList(),
                  onChanged: (String? v) {
                    if (v != null) {
                      setState(() {
                        _from = v;
                      });
                    }
                  },
                ),
              ),
              IconButton(
                icon: const Icon(Icons.swap_horiz),
                onPressed: () {
                  setState(() {
                    String tmp = _from;
                    _from = _to;
                    _to = tmp;
                  });
                },
              ),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _to,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'إلى',
                  ),
                  items: units.map((String u) {
                    return DropdownMenuItem<String>(
                        value: u, child: Text(u));
                  }).toList(),
                  onChanged: (String? v) {
                    if (v != null) {
                      setState(() {
                        _to = v;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              child: Text(
                result == null
                    ? 'اكتب قيمة صحيحة'
                    : '${formatNumber(result)} $_to',
                style:
                    const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// مؤقّت التركيز
// ---------------------------------------------------------------------------

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  static const int _focusSeconds = 25 * 60;
  static const int _breakSeconds = 5 * 60;

  int _secondsLeft = _focusSeconds;
  bool _isFocus = true;
  bool _running = false;
  int _sessions = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() {
        _running = false;
      });
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
        setState(() {
          _secondsLeft--;
          if (_secondsLeft <= 0) {
            SystemSound.play(SystemSoundType.alert);
            if (_isFocus) {
              _sessions++;
              _isFocus = false;
              _secondsLeft = _breakSeconds;
            } else {
              _isFocus = true;
              _secondsLeft = _focusSeconds;
            }
          }
        });
      });
      setState(() {
        _running = true;
      });
    }
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _isFocus = true;
      _secondsLeft = _focusSeconds;
    });
  }

  String get _timeText {
    int m = _secondsLeft ~/ 60;
    int s = _secondsLeft % 60;
    String mm = m.toString().padLeft(2, '0');
    String ss = s.toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    int total = _isFocus ? _focusSeconds : _breakSeconds;
    double progress = 1 - (_secondsLeft / total);
    return Scaffold(
      appBar: AppBar(title: const Text('مؤقّت التركيز')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                _isFocus ? 'وقت المذاكرة' : 'وقت الراحة',
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox(
                    width: 230,
                    height: 230,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 12,
                    ),
                  ),
                  Text(
                    _timeText,
                    style: const TextStyle(
                        fontSize: 52, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('جلسات خلصتها: $_sessions',
                  style: const TextStyle(fontSize: 17)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: _toggle,
                    icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                    label: Text(_running ? 'إيقاف مؤقت' : 'ابدأ'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('من الأول'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// بطاقات المراجعة
// ---------------------------------------------------------------------------

class FlashCard {
  final String question;
  final String answer;
  const FlashCard(this.question, this.answer);
}

const List<FlashCard> _builtInCards = <FlashCard>[
  FlashCard('عرّف: قانون التثاقل الكوني',
      'كل جسمين في الكون يتجاذبان بقوة تتناسب طردياً مع حاصل ضرب كتلتيهما وعكسياً مع مربع المسافة بينهما'),
  FlashCard('عرّف: شدة المجال التثاقلي',
      'قوة التثاقل المؤثرة على وحدة الكتلة عند نقطة في المجال، ووحدتها نيوتن/كجم'),
  FlashCard('عرّف: الجهد التثاقلي',
      'طاقة الوضع التثاقلية لوحدة الكتلة عند نقطة، ووحدته جول/كجم'),
  FlashCard('عرّف: طاقة الوضع التثاقلية',
      'الشغل المبذول ضد مجال الجاذبية لرفع جسم إلى ارتفاع معين، وتساوي ك × د × ع'),
  FlashCard('علل: طاقة الوضع التثاقلية سالبة الإشارة',
      'لأن الشغل مبذول ضد مجال الجاذبية'),
  FlashCard('علل: لا يتقاطع خطان من خطوط المجال التثاقلي',
      'لأن للمجال اتجاهاً واحداً فقط عند كل نقطة'),
  FlashCard('عرّف: الثقل',
      'قوة جذب الأرض للجسم، ويساوي الكتلة × عجلة الجاذبية'),
  FlashCard('علل: القمر الاصطناعي في حالة انعدام وزن',
      'لأنه في حالة سقوط حر داخل مجال الجاذبية، فتتساوى قوة التثاقل مع قوة الطرد المركزي'),
  FlashCard('عرّف: العجلة المركزية',
      'عجلة الجسم المتحرك في مسار دائري باتجاه المركز، وتساوي مربع السرعة مقسوماً على نصف القطر'),
  FlashCard('عرّف: هاليد الألكيل',
      'مركب عضوي نتج عن إحلال ذرة هالوجين أو أكثر محل ذرة هيدروجين أو أكثر في الألكان، وصيغته العامة CnH2n+1X'),
  FlashCard('عرّف: الزمرة الوظيفية',
      'ذرة أو مجموعة ذرات تحل محل هيدروجين في المركب الهيدروكربوني وتكسبه خواصه المميزة'),
  FlashCard('عرّف: الكحولات',
      'مشتقات هيدروكربونية تحتوي على مجموعة الهيدروكسيل OH مرتبطة بذرة كربون، وصيغتها العامة CnH2n+1OH'),
  FlashCard('ما الفرق بين الكحول الأولي والثانوي والثالثي؟',
      'حسب نوع ذرة الكربون الحاملة لمجموعة OH: أولية أو ثانوية أو ثالثية'),
  FlashCard('عرّف: الإيثرات',
      'مركبات صيغتها العامة R-O-R وتحتوي على ذرة أكسجين بين مجموعتي ألكيل'),
  FlashCard('اذكر استخداماً لرابع كلوريد الكربون',
      'يستخدم في إطفاء الحرائق وفي الغسيل الجاف كمذيب للمواد العضوية'),
  FlashCard('كيف تُحضَّر هاليدات الألكيل من الألكانات؟',
      'بتفاعل الألكان مع الهالوجين في وجود ضوء الشمس (تفاعل إحلال)'),
  FlashCard('عرّف: قانون أوم',
      'شدة التيار المار في موصل تتناسب طردياً مع فرق الجهد بين طرفيه عند ثبوت درجة الحرارة'),
  FlashCard('عرّف: التردد',
      'عدد الموجات أو الاهتزازات الكاملة في الثانية الواحدة، ووحدته هرتز'),
  FlashCard('عرّف: طول الموجة',
      'المسافة بين قمتين متتاليتين أو قاعين متتاليين في الموجة'),
  FlashCard('علل: سرعة الكواكب القريبة من الشمس أكبر',
      'لأن قوة الجذب المركزي عليها أكبر لقربها من الشمس'),
  FlashCard('عرّف: عدد المولات',
      'كتلة المادة بالجرام مقسومة على كتلتها المولية'),
  FlashCard('ما وحدة قياس شدة المجال التثاقلي؟', 'نيوتن/كجم'),
  FlashCard('ما قيمة ثابت التثاقل الكوني جـ؟', '6.67×10⁻¹¹'),
  FlashCard('علل: الأجسام مختلفة الكتلة تصل الأرض في نفس الزمن',
      'لأن عجلة الجاذبية ثابتة لجميع الأجسام عند نفس المكان'),
];

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  List<FlashCard> _ownCards = <FlashCard>[];
  List<int> _order = <int>[];
  int _pos = 0;
  bool _flipped = false;

  List<FlashCard> get _allCards {
    List<FlashCard> all = <FlashCard>[];
    all.addAll(_builtInCards);
    all.addAll(_ownCards);
    return all;
  }

  @override
  void initState() {
    super.initState();
    _order = List<int>.generate(_builtInCards.length, (int i) => i);
    _loadOwn();
  }

  Future<void> _loadOwn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('own_flashcards');
    if (raw != null) {
      List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      setState(() {
        _ownCards = decoded.map((dynamic e) {
          Map<String, dynamic> m = e as Map<String, dynamic>;
          return FlashCard(m['q'].toString(), m['a'].toString());
        }).toList();
        _order = List<int>.generate(_allCards.length, (int i) => i);
      });
    }
  }

  Future<void> _persistOwn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<Map<String, String>> data = _ownCards
        .map((FlashCard c) =>
            <String, String>{'q': c.question, 'a': c.answer})
        .toList();
    await prefs.setString('own_flashcards', jsonEncode(data));
  }

  void _shuffle() {
    setState(() {
      _order = List<int>.generate(_allCards.length, (int i) => i);
      _order.shuffle(math.Random());
      _pos = 0;
      _flipped = false;
    });
  }

  void _next() {
    setState(() {
      _pos = (_pos + 1) % _order.length;
      _flipped = false;
    });
  }

  void _previous() {
    setState(() {
      _pos = (_pos - 1 + _order.length) % _order.length;
      _flipped = false;
    });
  }

  Future<void> _addCard() async {
    TextEditingController qCtrl = TextEditingController();
    TextEditingController aCtrl = TextEditingController();
    bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('بطاقة جديدة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: qCtrl,
                decoration: const InputDecoration(labelText: 'السؤال'),
              ),
              TextField(
                controller: aCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'الإجابة'),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('حفظ'),
            ),
          ],
        );
      },
    );
    if (ok == true && qCtrl.text.trim().isNotEmpty) {
      setState(() {
        _ownCards.add(FlashCard(qCtrl.text.trim(), aCtrl.text.trim()));
        _order = List<int>.generate(_allCards.length, (int i) => i);
        _pos = _order.length - 1;
        _flipped = false;
      });
      _persistOwn();
    }
  }

  @override
  Widget build(BuildContext context) {
    List<FlashCard> all = _allCards;
    FlashCard card = all[_order[_pos]];
    return Scaffold(
      appBar: AppBar(
        title: const Text('بطاقات المراجعة'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'خلط',
            onPressed: _shuffle,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'بطاقة جديدة',
            onPressed: _addCard,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: <Widget>[
            Text('بطاقة ${_pos + 1} من ${_order.length}'),
            const SizedBox(height: 16),
            Expanded(
              child: InkWell(
                onTap: () {
                  setState(() {
                    _flipped = !_flipped;
                  });
                },
                child: Card(
                  color: _flipped
                      ? Theme.of(context).colorScheme.secondaryContainer
                      : Theme.of(context).colorScheme.primaryContainer,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        _flipped ? card.answer : card.question,
                        style: const TextStyle(fontSize: 22, height: 1.7),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(_flipped ? 'اضغط البطاقة عشان ترجع للسؤال'
                : 'فكّر في الإجابة، وبعدين اضغط البطاقة'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: _previous,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('السابقة'),
                ),
                FilledButton.icon(
                  onPressed: _next,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('التالية'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// عدّاد الامتحان
// ---------------------------------------------------------------------------

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key});

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen> {
  DateTime _target = DateTime(2027, 4, 11);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('exam_date');
    if (raw != null) {
      DateTime? parsed = DateTime.tryParse(raw);
      if (parsed != null) {
        setState(() {
          _target = parsed;
        });
      }
    }
  }

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _target,
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2028, 12, 31),
    );
    if (picked != null) {
      setState(() {
        _target = picked;
      });
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('exam_date', picked.toIso8601String());
    }
  }

  @override
  Widget build(BuildContext context) {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime targetDay = DateTime(_target.year, _target.month, _target.day);
    int days = targetDay.difference(today).inDays;
    int weeks = days ~/ 7;
    return Scaffold(
      appBar: AppBar(title: const Text('عدّاد الامتحان')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text('باقي على الامتحان',
                  style: TextStyle(fontSize: 22)),
              const SizedBox(height: 16),
              Text(
                days >= 0 ? '$days' : '0',
                style: TextStyle(
                  fontSize: 96,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const Text('يوم', style: TextStyle(fontSize: 24)),
              const SizedBox(height: 12),
              Text('يعني حوالي $weeks أسبوع',
                  style: const TextStyle(fontSize: 17)),
              const SizedBox(height: 8),
              Text(
                  'تاريخ الامتحان: ${_target.year}/${_target.month}/${_target.day}'),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.edit_calendar),
                label: const Text('غيّر التاريخ'),
              ),
              const SizedBox(height: 24),
              const Text(
                'كل يوم مذاكرة بيقرّبك خطوة. انت قدها يا عباس.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// مهام اليوم
// ---------------------------------------------------------------------------

class TaskItem {
  String text;
  bool done;
  TaskItem(this.text, this.done);
}

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  List<TaskItem> _tasks = <TaskItem>[];
  final TextEditingController _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('tasks');
    if (raw != null) {
      List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      setState(() {
        _tasks = decoded.map((dynamic e) {
          Map<String, dynamic> m = e as Map<String, dynamic>;
          return TaskItem(m['text'].toString(), m['done'] == true);
        }).toList();
      });
    }
  }

  Future<void> _persist() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> data = _tasks
        .map((TaskItem t) =>
            <String, dynamic>{'text': t.text, 'done': t.done})
        .toList();
    await prefs.setString('tasks', jsonEncode(data));
  }

  void _add() {
    String text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _tasks.add(TaskItem(text, false));
      _ctrl.clear();
    });
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    DateTime now = DateTime.now();
    int doneCount = _tasks.where((TaskItem t) => t.done).length;
    return Scaffold(
      appBar: AppBar(title: const Text('مهام اليوم')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'اليوم: ${now.year}/${now.month}/${now.day} — '
                  'خلصت $doneCount من ${_tasks.length}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'مهمة جديدة... مثال: كيمياء الدرس 3',
                        ),
                        onSubmitted: (String v) => _add(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: _add,
                      child: const Text('ضيف'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _tasks.isEmpty
                ? const Center(child: Text('ما في مهام لسه، ضيف أول مهمة'))
                : ListView.builder(
                    itemCount: _tasks.length,
                    itemBuilder: (BuildContext context, int index) {
                      TaskItem task = _tasks[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        child: CheckboxListTile(
                          value: task.done,
                          title: Text(
                            task.text,
                            style: TextStyle(
                              decoration: task.done
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          onChanged: (bool? v) {
                            setState(() {
                              task.done = v ?? false;
                            });
                            _persist();
                          },
                          secondary: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () {
                              setState(() {
                                _tasks.removeAt(index);
                              });
                              _persist();
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// الإعدادات
// ---------------------------------------------------------------------------

class SettingsScreen extends StatelessWidget {
  final bool darkMode;
  final int accentIndex;
  final List<Color> accentColors;
  final List<String> accentNames;
  final ValueChanged<bool> onDarkChanged;
  final ValueChanged<int> onAccentChanged;

  const SettingsScreen({
    super.key,
    required this.darkMode,
    required this.accentIndex,
    required this.accentColors,
    required this.accentNames,
    required this.onDarkChanged,
    required this.onAccentChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          SwitchListTile(
            title: const Text('الوضع الليلي'),
            value: darkMode,
            onChanged: onDarkChanged,
          ),
          const SizedBox(height: 16),
          const Text(
            'لون التطبيق:',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: List<Widget>.generate(accentColors.length, (int i) {
              bool selected = i == accentIndex;
              return InkWell(
                onTap: () => onAccentChanged(i),
                child: Column(
                  children: <Widget>[
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: accentColors[i],
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? Theme.of(context).colorScheme.onSurface
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: selected
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(height: 4),
                    Text(accentNames[i]),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
