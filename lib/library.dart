import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'render.dart';

class LawEntry {
  final String chapter;
  final String name;
  final String formula;
  final String meaning;
  const LawEntry(this.chapter, this.name, this.formula, this.meaning);
}

const List<LawEntry> _laws = <LawEntry>[
  // المجال التثاقلي
  LawEntry('المجال التثاقلي', 'قانون التثاقل الكوني',
      'ق = جـ × ك1 × ك2 / ف^2',
      'ق: قوة التجاذب (نيوتن)، جـ: ثابت التثاقل، ك1 وك2: الكتلتان (كجم)، ف: المسافة بينهما (متر)'),
  LawEntry('المجال التثاقلي', 'شدة المجال التثاقلي', 'ش = جـ × ك / ف^2',
      'ش: شدة المجال (نيوتن/كجم)، ك: كتلة الجسم المولّد للمجال، ف: البعد عن مركزه'),
  LawEntry('المجال التثاقلي', 'الثقل (الوزن)', 'ث = ك × د',
      'ث: الثقل (نيوتن)، ك: الكتلة (كجم)، د: عجلة الجاذبية = 9.8 م/ث²'),
  LawEntry('المجال التثاقلي', 'طاقة الوضع التثاقلية', 'ط = ك × د × ع',
      'ط: طاقة الوضع (جول)، ك: الكتلة، ع: الارتفاع عن سطح الأرض (متر)'),
  LawEntry('المجال التثاقلي', 'الجهد التثاقلي', 'جه = -جـ × ك / ف',
      'جه: الجهد (جول/كجم)، وهو طاقة الوضع لوحدة الكتلة'),
  // الحركة الدائرية
  LawEntry('الحركة الدائرية', 'العجلة المركزية', 'عج = س^2 / نق',
      'عج: العجلة المركزية (م/ث²)، س: السرعة الخطية، نق: نصف قطر المسار'),
  LawEntry('الحركة الدائرية', 'القوة المركزية', 'ق = ك × س^2 / نق',
      'ق: القوة المركزية (نيوتن)، ك: الكتلة، س: السرعة، نق: نصف القطر'),
  LawEntry('الحركة الدائرية', 'السرعة الخطية', 'س = 2 × π × نق / ز',
      'س: السرعة الخطية، نق: نصف القطر، ز: الزمن الدوري'),
  // الموجات والضوء
  LawEntry('الموجات والضوء', 'سرعة الموجة', 'س = ذ × ل',
      'س: سرعة الموجة، ذ: التردد (هرتز)، ل: طول الموجة (متر)'),
  LawEntry('الموجات والضوء', 'قانون الانكسار', 'جا ز1 / جا ز2 = ثابت',
      'ز1: زاوية السقوط، ز2: زاوية الانكسار'),
  LawEntry('الموجات والضوء', 'معامل الانكسار', 'م = س1 / س2',
      'م: معامل الانكسار، س1: سرعة الضوء في الوسط الأول، س2: في الوسط الثاني'),
  // الكهرباء
  LawEntry('الكهرباء', 'قانون أوم', 'ج = ت × م',
      'ج: فرق الجهد (فولت)، ت: شدة التيار (أمبير)، م: المقاومة (أوم)'),
  LawEntry('الكهرباء', 'القدرة الكهربية', 'قد = ج × ت',
      'قد: القدرة (واط)، ج: فرق الجهد، ت: شدة التيار'),
  LawEntry('الكهرباء', 'المقاومة المكافئة على التوالي', 'م = م1 + م2 + م3',
      'م: المقاومة المكافئة، م1 وم2 وم3: المقاومات المتصلة على التوالي'),
  LawEntry('الكهرباء', 'المقاومة المكافئة على التوازي',
      '1 / م = 1 / م1 + 1 / م2',
      'م: المقاومة المكافئة للمقاومات المتصلة على التوازي'),
  LawEntry('الكهرباء', 'شدة التيار', 'ت = شح / ز',
      'ت: شدة التيار (أمبير)، شح: الشحنة (كولوم)، ز: الزمن (ثانية)'),
  // الفيزياء الحديثة
  LawEntry('الفيزياء الحديثة', 'طاقة الفوتون', 'ط = هـ × ذ',
      'ط: طاقة الفوتون (جول)، هـ: ثابت بلانك، ذ: التردد'),
  LawEntry('الفيزياء الحديثة', 'تكافؤ الكتلة والطاقة', 'ط = ك × س^2',
      'ط: الطاقة، ك: الكتلة، س: سرعة الضوء'),
  // كيمياء
  LawEntry('كيمياء', 'عدد المولات', 'ن = الكتلة / الكتلة المولية',
      'ن: عدد المولات، الكتلة بالجرام، الكتلة المولية جم/مول'),
  LawEntry('كيمياء', 'التركيز المولاري', 'التركيز = ن / ح',
      'التركيز (مول/لتر)، ن: عدد المولات، ح: حجم المحلول (لتر)'),
  LawEntry('كيمياء', 'الرقم الهيدروجيني', 'pH = -log[H+]',
      'pH: الرقم الهيدروجيني، [H+]: تركيز أيونات الهيدروجين'),
  LawEntry('كيمياء', 'قانون الغاز العام', 'ض × ح = ن × ث × د',
      'ض: الضغط، ح: الحجم، ن: عدد المولات، ث: ثابت الغازات، د: درجة الحرارة بالكلفن'),
];

/// مكتبة قوانين الفيزياء والكيمياء مرتبة حسب الأبواب، مع بحث.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    List<LawEntry> filtered = _laws.where((LawEntry e) {
      return _query.isEmpty ||
          e.name.contains(_query) ||
          e.chapter.contains(_query);
    }).toList();

    List<Widget> children = <Widget>[];
    String lastChapter = '';
    for (LawEntry e in filtered) {
      if (e.chapter != lastChapter) {
        lastChapter = e.chapter;
        children.add(Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 6),
          child: Text(
            e.chapter,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ));
      }
      children.add(Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                e.name,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              EquationText(text: e.formula, fontSize: 24),
              const SizedBox(height: 8),
              Text(e.meaning),
            ],
          ),
        ),
      ));
    }
    if (filtered.isEmpty) {
      children.add(const Padding(
        padding: EdgeInsets.all(24),
        child: Text('ما في قانون بالاسم ده'),
      ));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('مكتبة القوانين')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'ابحث عن قانون...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (String v) {
                setState(() {
                  _query = v.trim();
                });
              },
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

class ConstantEntry {
  final String name;
  final String display;
  final String copyText;
  const ConstantEntry(this.name, this.display, this.copyText);
}

const List<ConstantEntry> _constants = <ConstantEntry>[
  ConstantEntry('ثابت التثاقل الكوني جـ', '6.67×10^-11', '6.67e-11'),
  ConstantEntry('عجلة الجاذبية الأرضية د', '9.8', '9.8'),
  ConstantEntry('سرعة الضوء س', '3×10^8', '3e8'),
  ConstantEntry('ثابت بلانك هـ', '6.63×10^-34', '6.63e-34'),
  ConstantEntry('شحنة الإلكترون', '1.6×10^-19', '1.6e-19'),
  ConstantEntry('عدد أفوجادرو', '6.02×10^23', '6.02e23'),
  ConstantEntry('ثابت الغازات العام ث', '8.31', '8.31'),
  ConstantEntry('نصف قطر الأرض', '6.37×10^6', '6.37e6'),
  ConstantEntry('كتلة الأرض', '5.98×10^24', '5.98e24'),
];

/// الثوابت الفيزيائية، اضغط للنسخ.
class ConstantsScreen extends StatelessWidget {
  const ConstantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الثوابت')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _constants.length,
        itemBuilder: (BuildContext context, int index) {
          ConstantEntry c = _constants[index];
          return Card(
            child: ListTile(
              title: Text(c.name),
              subtitle: EquationText(text: c.display, fontSize: 20),
              trailing: const Icon(Icons.copy),
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: c.copyText));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('اتنسخ: ${c.copyText}')),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}
