import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_banner.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const App());
  _initAds();
}

Future<void> _initAds() async {
  try {
    await MobileAds.instance.initialize();
  } catch (e) {
    debugPrint('Ads init failed: $e');
  }
}

// ───────────── الألوان ─────────────
class P {
  final Color bg, surface, ink, mute, line, accent, onAccent, soft;
  const P({
    required this.bg,
    required this.surface,
    required this.ink,
    required this.mute,
    required this.line,
    required this.accent,
    required this.onAccent,
    required this.soft,
  });

  static const light = P(
    bg: Color(0xFFEEF1F7),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF141A2E),
    mute: Color(0xFF6B7391),
    line: Color(0xFFE1E5F0),
    accent: Color(0xFF4F46FF),
    onAccent: Color(0xFFFFFFFF),
    soft: Color(0xFFE9E8FF),
  );

  static const dark = P(
    bg: Color(0xFF0D1120),
    surface: Color(0xFF171D33),
    ink: Color(0xFFEDEFFA),
    mute: Color(0xFF8C93B3),
    line: Color(0xFF252C48),
    accent: Color(0xFF8A84FF),
    onAccent: Color(0xFF0D1120),
    soft: Color(0xFF26284F),
  );
}

// ───────────── البيانات ─────────────
class Unit {
  final String sym, name;
  final double f; // المعامل نحو الوحدة الأساسية
  const Unit(this.sym, this.name, this.f);
}

class Cat {
  final String name;
  final List<Unit> units;
  final bool temp;
  const Cat(this.name, this.units, {this.temp = false});
}

const cats = <Cat>[
  Cat('الطول', [
    Unit('m', 'متر', 1),
    Unit('km', 'كيلومتر', 1000),
    Unit('cm', 'سنتيمتر', 0.01),
    Unit('mm', 'مليمتر', 0.001),
    Unit('mi', 'ميل', 1609.344),
    Unit('yd', 'ياردة', 0.9144),
    Unit('ft', 'قدم', 0.3048),
    Unit('in', 'بوصة', 0.0254),
  ]),
  Cat('الوزن', [
    Unit('kg', 'كيلوغرام', 1),
    Unit('g', 'غرام', 0.001),
    Unit('mg', 'مليغرام', 0.000001),
    Unit('t', 'طن', 1000),
    Unit('lb', 'رطل', 0.45359237),
    Unit('oz', 'أونصة', 0.028349523),
  ]),
  Cat('الحرارة', [
    Unit('°C', 'مئوية', 1),
    Unit('°F', 'فهرنهايت', 1),
    Unit('K', 'كلفن', 1),
  ], temp: true),
  Cat('المساحة', [
    Unit('m²', 'متر مربع', 1),
    Unit('km²', 'كيلومتر مربع', 1000000),
    Unit('ha', 'هكتار', 10000),
    Unit('ft²', 'قدم مربع', 0.09290304),
    Unit('ac', 'فدان', 4046.8564),
  ]),
  Cat('الحجم', [
    Unit('L', 'لتر', 1),
    Unit('mL', 'مليلتر', 0.001),
    Unit('m³', 'متر مكعب', 1000),
    Unit('gal', 'غالون', 3.785411784),
    Unit('cup', 'كوب', 0.2365882),
  ]),
  Cat('السرعة', [
    Unit('km/h', 'كم/ساعة', 1 / 3.6),
    Unit('m/s', 'متر/ثانية', 1),
    Unit('mph', 'ميل/ساعة', 0.44704),
    Unit('kn', 'عقدة', 0.514444),
  ]),
  Cat('الوقت', [
    Unit('s', 'ثانية', 1),
    Unit('min', 'دقيقة', 60),
    Unit('h', 'ساعة', 3600),
    Unit('d', 'يوم', 86400),
    Unit('w', 'أسبوع', 604800),
  ]),
  Cat('البيانات', [
    Unit('B', 'بايت', 1),
    Unit('KB', 'كيلوبايت', 1024),
    Unit('MB', 'ميغابايت', 1048576),
    Unit('GB', 'غيغابايت', 1073741824),
    Unit('TB', 'تيرابايت', 1099511627776),
  ]),
];

double toCelsius(String s, double v) {
  switch (s) {
    case '°F':
      return (v - 32) * 5 / 9;
    case 'K':
      return v - 273.15;
    default:
      return v;
  }
}

double fromCelsius(String s, double v) {
  switch (s) {
    case '°F':
      return v * 9 / 5 + 32;
    case 'K':
      return v + 273.15;
    default:
      return v;
  }
}

double convert(Cat c, double v, Unit a, Unit b) {
  if (c.temp) return fromCelsius(b.sym, toCelsius(a.sym, v));
  return v * a.f / b.f;
}

String fmt(double n) {
  if (n.isNaN || n.isInfinite) return '—';
  final abs = n.abs();
  if (n != 0 && (abs >= 1e12 || abs < 1e-6)) return n.toStringAsExponential(4);
  if (abs >= 1e9) return n.toStringAsFixed(0);
  var s = n.toStringAsPrecision(9);
  if (s.contains('e')) return s;
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return s;
}

double parseInput(String t) {
  const ar = '٠١٢٣٤٥٦٧٨٩';
  final fixed = t
      .split('')
      .map((c) => ar.contains(c) ? ar.indexOf(c).toString() : c)
      .join()
      .replaceAll(',', '.');
  return double.tryParse(fixed) ?? 0;
}

// ───────────── التطبيق ─────────────
class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  ThemeMode mode = ThemeMode.system;

  ThemeData _theme(P p, Brightness b) => ThemeData(
        useMaterial3: true,
        brightness: b,
        scaffoldBackgroundColor: p.bg,
        colorSchemeSeed: p.accent,
      );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'محوّل الوحدات',
      themeMode: mode,
      theme: _theme(P.light, Brightness.light),
      darkTheme: _theme(P.dark, Brightness.dark),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: Home(
        onToggleTheme: (isDark) => setState(
            () => mode = isDark ? ThemeMode.light : ThemeMode.dark),
      ),
    );
  }
}

class Home extends StatefulWidget {
  final void Function(bool isDark) onToggleTheme;
  const Home({super.key, required this.onToggleTheme});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int ci = 0, fi = 0, ti = 1;
  final ctl = TextEditingController(text: '1');

  Cat get cat => cats[ci];

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  void pickCat(int i) => setState(() {
        ci = i;
        fi = 0;
        ti = 1;
      });

  void pickFrom(int i) => setState(() {
        fi = i;
        if (ti == fi) ti = (fi == 0) ? 1 : 0;
      });

  void pickTo(int i) => setState(() => ti = i);

  void swap() => setState(() {
        final t = fi;
        fi = ti;
        ti = t;
      });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final p = dark ? P.dark : P.light;
    final v = parseInput(ctl.text);
    final a = cat.units[fi], b = cat.units[ti];
    final out = convert(cat, v, a, b);

    return Scaffold(
      backgroundColor: p.bg,
      bottomNavigationBar: const AdBanner(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            _header(p, dark),
            const SizedBox(height: 16),
            _chips(p),
            const SizedBox(height: 14),
            Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  children: [
                    _card(
                      p: p,
                      bg: p.surface,
                      fg: p.ink,
                      pill: p.soft,
                      pillFg: p.accent,
                      label: 'من',
                      selected: fi,
                      onPick: pickFrom,
                      child: TextField(
                        controller: ctl,
                        onChanged: (_) => setState(() {}),
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.right,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true, signed: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9٠-٩.,\-]')),
                        ],
                        style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            color: p.ink),
                        cursorColor: p.accent,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _card(
                      p: p,
                      bg: p.accent,
                      fg: p.onAccent,
                      pill: p.onAccent.withOpacity(0.18),
                      pillFg: p.onAccent,
                      label: 'إلى',
                      selected: ti,
                      onPick: pickTo,
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            fmt(out),
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w800,
                                color: p.onAccent),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Material(
                  color: p.ink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: p.bg, width: 4),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: swap,
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: Icon(Icons.swap_vert_rounded, color: p.bg),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 14, 4, 4),
              child: Center(
                child: Text(
                  '1 ${a.sym} = ${fmt(convert(cat, 1, a, b))} ${b.sym}',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: p.mute, fontSize: 14),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
              child: Text('كل التحويلات',
                  style: TextStyle(
                      color: p.ink, fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            _list(p, v),
          ],
        ),
      ),
    );
  }

  Widget _header(P p, bool dark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('محوّل الوحدات',
            style: TextStyle(
                fontSize: 26, fontWeight: FontWeight.w800, color: p.ink)),
        Material(
          color: p.surface,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => widget.onToggleTheme(dark),
            child: SizedBox(
              width: 42,
              height: 42,
              child: Icon(Icons.brightness_6_rounded, color: p.ink, size: 20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _chips(P p) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final sel = i == ci;
          return Material(
            color: sel ? p.accent : p.surface,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => pickCat(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Center(
                  child: Text(
                    cats[i].name,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: sel ? p.onAccent : p.mute,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _card({
    required P p,
    required Color bg,
    required Color fg,
    required Color pill,
    required Color pillFg,
    required String label,
    required int selected,
    required ValueChanged<int> onPick,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: TextStyle(color: fg.withOpacity(0.7), fontSize: 13)),
              PopupMenuButton<int>(
                onSelected: onPick,
                itemBuilder: (_) => [
                  for (var i = 0; i < cat.units.length; i++)
                    PopupMenuItem(
                      value: i,
                      child: Text('${cat.units[i].name}  (${cat.units[i].sym})'),
                    ),
                ],
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: pill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(cat.units[selected].name,
                          style: TextStyle(
                              color: pillFg,
                              fontWeight: FontWeight.w700,
                              fontSize: 15)),
                      const SizedBox(width: 4),
                      Icon(Icons.keyboard_arrow_down_rounded,
                          color: pillFg, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _list(P p, double v) {
    final a = cat.units[fi];
    final rows = <Widget>[];
    for (var i = 0; i < cat.units.length; i++) {
      if (i == fi) continue;
      final u = cat.units[i];
      final current = i == ti;
      rows.add(InkWell(
        onTap: () => pickTo(i),
        child: Container(
          color: current ? p.soft : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(u.name,
                  style: TextStyle(
                      fontSize: 16,
                      color: current ? p.accent : p.ink,
                      fontWeight: FontWeight.w500)),
              Text('${fmt(convert(cat, v, a, u))} ${u.sym}',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                      fontSize: 16,
                      color: current ? p.accent : p.ink,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ));
      rows.add(Divider(height: 1, thickness: 1, color: p.line));
    }
    if (rows.isNotEmpty) rows.removeLast();
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(children: rows),
    );
  }
}
