import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'equations.dart';
import 'library.dart';
import 'solver.dart';
import 'tools.dart';

void main() {
  runApp(const MaadalatiApp());
}

const List<Color> _accentColors = <Color>[
  Colors.teal,
  Colors.blue,
  Colors.deepPurple,
  Colors.deepOrange,
  Colors.green,
  Colors.pink,
];

const List<String> _accentNames = <String>[
  'أخضر مزرق',
  'أزرق',
  'بنفسجي',
  'برتقالي',
  'أخضر',
  'وردي',
];

class MaadalatiApp extends StatefulWidget {
  const MaadalatiApp({super.key});

  @override
  State<MaadalatiApp> createState() => _MaadalatiAppState();
}

class _MaadalatiAppState extends State<MaadalatiApp> {
  bool _darkMode = false;
  int _accentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = prefs.getBool('dark_mode') ?? false;
      _accentIndex = prefs.getInt('accent_index') ?? 0;
      if (_accentIndex < 0 || _accentIndex >= _accentColors.length) {
        _accentIndex = 0;
      }
    });
  }

  Future<void> _setDark(bool value) async {
    setState(() {
      _darkMode = value;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
  }

  Future<void> _setAccent(int index) async {
    setState(() {
      _accentIndex = index;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('accent_index', index);
  }

  @override
  Widget build(BuildContext context) {
    Color seed = _accentColors[_accentIndex];
    return MaterialApp(
      title: 'معادلاتي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      builder: (BuildContext context, Widget? child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HomeScreen(
        darkMode: _darkMode,
        accentIndex: _accentIndex,
        onDarkChanged: _setDark,
        onAccentChanged: _setAccent,
      ),
    );
  }
}

class ToolEntry {
  final String title;
  final String subtitle;
  final IconData icon;
  final WidgetBuilder builder;
  const ToolEntry(this.title, this.subtitle, this.icon, this.builder);
}

class HomeScreen extends StatelessWidget {
  final bool darkMode;
  final int accentIndex;
  final ValueChanged<bool> onDarkChanged;
  final ValueChanged<int> onAccentChanged;

  const HomeScreen({
    super.key,
    required this.darkMode,
    required this.accentIndex,
    required this.onDarkChanged,
    required this.onAccentChanged,
  });

  @override
  Widget build(BuildContext context) {
    List<ToolEntry> tools = <ToolEntry>[
      ToolEntry('كاتب المعادلات', 'اكتب وتظهر جميلة', Icons.edit_note,
          (BuildContext c) => const EquationWriterScreen()),
      ToolEntry('موازنة المعادلات', 'كيمياء تلقائياً', Icons.balance,
          (BuildContext c) => const BalancerScreen()),
      ToolEntry('الكتلة المولية', 'احسب من الصيغة', Icons.scale,
          (BuildContext c) => const MolarMassScreen()),
      ToolEntry('مكتبة القوانين', 'فيزياء وكيمياء', Icons.menu_book,
          (BuildContext c) => const LibraryScreen()),
      ToolEntry('حلّال المسائل', 'خطوة بخطوة', Icons.calculate,
          (BuildContext c) => const SolverScreen()),
      ToolEntry('الثوابت', 'اضغط للنسخ', Icons.numbers,
          (BuildContext c) => const ConstantsScreen()),
      ToolEntry('الجدول الدوري', 'أول 36 عنصر', Icons.grid_on,
          (BuildContext c) => const PeriodicTableScreen()),
      ToolEntry('محول الوحدات', 'طول وكتلة وزمن', Icons.swap_horiz,
          (BuildContext c) => const ConverterScreen()),
      ToolEntry('مؤقّت التركيز', '25 دقيقة مذاكرة', Icons.timer,
          (BuildContext c) => const PomodoroScreen()),
      ToolEntry('بطاقات المراجعة', 'تعريفات وعلل', Icons.style,
          (BuildContext c) => const FlashcardsScreen()),
      ToolEntry('عدّاد الامتحان', 'كم يوم باقي؟', Icons.hourglass_bottom,
          (BuildContext c) => const CountdownScreen()),
      ToolEntry('مهام اليوم', 'انجز واشطب', Icons.checklist,
          (BuildContext c) => const TasksScreen()),
      ToolEntry('الإعدادات', 'اللون والوضع الليلي', Icons.settings,
          (BuildContext c) => SettingsScreen(
                darkMode: darkMode,
                accentIndex: accentIndex,
                accentColors: _accentColors,
                accentNames: _accentNames,
                onDarkChanged: onDarkChanged,
                onAccentChanged: onAccentChanged,
              )),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('معادلاتي'),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              'أهلاً يا عباس، أدوات مذاكرتك كلها هنا',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.15,
              ),
              itemCount: tools.length,
              itemBuilder: (BuildContext context, int index) {
                ToolEntry tool = tools[index];
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: tool.builder),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            tool.icon,
                            size: 40,
                            color:
                                Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            tool.title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tool.subtitle,
                            style: const TextStyle(fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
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
