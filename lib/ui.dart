part of 'main.dart';

const navy = Color(0xff111214),
    blue = Color(0xff6862d8),
    green = Color(0xff00866A),
    red = Color(0xffD43751),
    snow = Color(0xffF6F6F6),
    border = Color(0xffF0F0F0),
    ice = Color(0xffF1F1F3),
    night = Color(0xff07111F),
    slate = Color(0xff101B2D),
    white = Colors.white;
const accent = [blue, Color(0xff9f99fb), Color(0xff0ea69a), Color(0xff93e0c3)];
const labels = ['Accueil', 'Marché', 'Portefeuille', 'Ordres', 'Profil'];
const icons = [
  LucideIcons.home,
  LucideIcons.candlestickChart,
  LucideIcons.pieChart,
  LucideIcons.clipboardList,
  LucideIcons.user,
];
final numbers = NumberFormat.decimalPattern('fr');
String numF(num n) =>
    numbers.format(n).replaceAll(RegExp(r'[\u00A0\u202F]'), ' ');
String fcfa(num n) => '${numF(n)} FCFA';
String dec(num n) => n.toStringAsFixed(2).replaceAll('.', ',');
String pct(num n) => "${n > 0 ? '+' : ''}${dec(n)} %";
ThemeData theme(bool dark) {
  final bg = dark ? night : snow,
      surface = dark ? slate : white,
      primary = dark ? const Color(0xffacbeff) : navy;
  final line = dark ? const Color(0xff24334b) : border;
  return ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    fontFamily: 'Manrope',
    scaffoldBackgroundColor: bg,
    cardColor: surface,
    dividerColor: line,
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      foregroundColor: dark ? white : navy,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      showDragHandle: true,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: rad(18)),
    ),
    switchTheme: SwitchThemeData(
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? blue
            : (dark ? const Color(0xff395076) : const Color(0xffd6dfef)),
      ),
      thumbColor: const WidgetStatePropertyAll(white),
      thumbIcon: const WidgetStatePropertyAll(Icon(Icons.circle, size: 0)),
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: navy,
      primary: primary,
      surface: surface,
      brightness: dark ? Brightness.dark : Brightness.light,
      onSurface: dark ? white : const Color(0xff18181b),
    ),
    dividerTheme: DividerThemeData(space: 1, thickness: 1, color: line),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: rad(13),
        borderSide: BorderSide(color: line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: rad(13),
        borderSide: BorderSide(color: line),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: dark ? primary : blue,
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

extension AppContext on BuildContext {
  Demo get d => DemoScope.of(this);
  bool get wide =>
      MediaQuery.sizeOf(this).shortestSide >= 600 ||
      MediaQuery.sizeOf(this).width >= 700;
  bool get dark => Theme.of(this).brightness == Brightness.dark;
  Color get ink => dark ? white : const Color(0xff18181b);
  Color get link => dark ? const Color(0xffadbeff) : blue;
  Color get muted => dark ? const Color(0xffacbdd6) : const Color(0xff707074);
  Color get chip => dark ? const Color(0xff1c3052) : ice;
  Color get paper => Theme.of(this).cardColor;
  Color sign(num n) => n < 0
      ? (dark ? const Color(0xffff879d) : red)
      : n == 0
      ? muted
      : (dark ? const Color(0xff56e3bf) : green);
  void open(Widget page) =>
      Navigator.push(this, MaterialPageRoute<void>(builder: (_) => page));
  void back() => Navigator.pop(this);
}

BorderRadius rad([double r = 14]) => BorderRadius.circular(r);
Widget gap([double n = 12]) => SizedBox(height: n, width: n);
Widget t(String s, [double size = 14, Color? color, int weight = 700]) => Text(
  s,
  style: TextStyle(
    fontSize: size,
    color: color,
    letterSpacing: size >= 26
        ? -1.15
        : size >= 18
        ? -.55
        : -.12,
    fontVariations: [FontVariation('wght', (weight - 80).toDouble())],
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
);
Widget fit(Widget w) =>
    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: w);
Widget col(List<Widget> list, [double spacing = 0]) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: spacing,
  children: list,
);
Widget row(Widget left, Widget right) => Row(
  children: [
    Expanded(child: left),
    gap(8),
    right,
  ],
);
Widget duo(Widget a, Widget b) => Row(
  children: [
    Expanded(child: a),
    gap(10),
    Expanded(child: b),
  ],
);
Widget pair(BuildContext c, Widget a, Widget b) => c.wide
    ? Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: a),
          gap(16),
          Expanded(child: b),
        ],
      )
    : col([a, b], 12);
Widget box(
  BuildContext c,
  List<Widget> children, {
  double pad = 16,
  double space = 0,
}) => Container(
  padding: EdgeInsets.all(pad),
  decoration: BoxDecoration(
    color: c.paper,
    borderRadius: rad(),
    border: Border.all(color: Theme.of(c).dividerColor),
    boxShadow: const [
      BoxShadow(color: Color(0x05111214), blurRadius: 14, offset: Offset(0, 4)),
    ],
  ),
  child: col(children, space),
);
Widget press(Widget child, VoidCallback tap) => Semantics(
  button: true,
  child: InkWell(borderRadius: rad(14), onTap: tap, child: child),
);
Widget icon(IconData i, String tip, VoidCallback f, [Color? color]) =>
    IconButton(
      tooltip: tip,
      onPressed: f,
      icon: Icon(i, size: 21, color: color),
    );
Widget pill(String label, Color color, [Color? bg]) => Container(
  decoration: BoxDecoration(
    color: bg ?? color.withValues(alpha: .09),
    borderRadius: rad(20),
  ),
  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
  child: t(label, 12, color, 800),
);
Widget delta(BuildContext c, num v) => pill(pct(v), c.sign(v));
Widget action(
  String label,
  VoidCallback f, {
  IconData? symbol,
  bool soft = false,
  Color color = navy,
}) => Builder(
  builder: (c) => FilledButton(
    onPressed: f,
    style: FilledButton.styleFrom(
      backgroundColor: soft ? c.chip : color,
      side: soft ? BorderSide(color: Theme.of(c).dividerColor) : null,
      foregroundColor: soft ? c.ink : white,
      minimumSize: const Size(0, 50),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      shape: RoundedRectangleBorder(borderRadius: rad(13)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (symbol != null) ...[Icon(symbol, size: 18), gap(7)],
        Flexible(child: fit(t(label, 14, null, 800))),
      ],
    ),
  ),
);
Widget stat(BuildContext c, String k, String v, [Color? color]) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 8),
  child: Row(
    children: [
      Expanded(child: t(k, 13, c.muted, 600)),
      gap(6),
      Expanded(
        child: Align(
          alignment: Alignment.centerRight,
          child: fit(t(v, 14, color ?? c.ink, 800)),
        ),
      ),
    ],
  ),
);
Widget heading(
  BuildContext c,
  String label, [
  String? link,
  VoidCallback? tap,
]) => row(
  t(label, 19, c.ink, 800),
  link == null
      ? const SizedBox.shrink()
      : TextButton(
          onPressed: tap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              t(link, 13, c.link, 700),
              gap(4),
              Icon(LucideIcons.arrowUpRight, size: 15, color: c.link),
            ],
          ),
        ),
);
Widget tabs(
  BuildContext c,
  List<String> items,
  int index,
  ValueChanged<int> change,
) =>
    items.first == 'Aperçu' || items.first == 'Actions' || items.first == 'Tous'
    ? Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Theme.of(c).dividerColor)),
        ),
        child: Row(
          children: [
            for (int i = 0; i < items.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == index,
                  child: press(
                    Container(
                      alignment: Alignment.center,
                      height: 43,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            width: 2.5,
                            color: i == index ? c.link : Colors.transparent,
                          ),
                        ),
                      ),
                      child: fit(
                        t(
                          items[i],
                          14,
                          i == index ? c.ink : c.muted,
                          i == index ? 800 : 600,
                        ),
                      ),
                    ),
                    () => change(i),
                  ),
                ),
              ),
          ],
        ),
      )
    : Container(
        decoration: BoxDecoration(color: c.chip, borderRadius: rad(15)),
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (int i = 0; i < items.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == index,
                  child: press(
                    Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      height: 34,
                      decoration: BoxDecoration(
                        color: index == i ? c.paper : null,
                        borderRadius: rad(12),
                      ),
                      child: fit(
                        t(items[i], 13, index == i ? c.ink : c.muted, 800),
                      ),
                    ),
                    () => change(i),
                  ),
                ),
              ),
          ],
        ),
      );
Widget entries(List<Widget> items) => col([
  for (int i = 0; i < items.length; i++) ...[
    if (i > 0) const Divider(),
    items[i],
  ],
]);
Widget line(
  BuildContext c,
  String title,
  VoidCallback f, {
  IconData? symbol,
  Widget? leading,
  String? sub,
  Widget? end,
}) => press(
  Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        if (leading != null) ...[leading, gap(10)],
        if (symbol != null) ...[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: c.chip, borderRadius: rad(12)),
            child: Icon(symbol, color: c.link, size: 18),
          ),
          gap(),
        ],
        Expanded(
          child: col([
            t(title, title == "Échanges exceptionnels" ? 12 : 14, c.ink, 800),
            if (sub != null) t(sub, 12, c.muted, 600),
          ], 3),
        ),
        gap(6),
        end ?? Icon(LucideIcons.chevronRight, color: c.muted, size: 17),
      ],
    ),
  ),
  f,
);
Widget badge(BuildContext c) => Tooltip(
  message: "Données fictives, aucun ordre réel",
  child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(borderRadius: rad(8), color: c.chip),
    child: t('DÉMO', 10, c.muted, 700),
  ),
);
Widget scroll(
  BuildContext c,
  List<Widget> list, {
  double max = 1200,
  Key? key,
}) => Align(
  alignment: Alignment.topCenter,
  child: ConstrainedBox(
    constraints: BoxConstraints(maxWidth: c.wide ? max : 620),
    child: SingleChildScrollView(
      key: key,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(13, 6, 13, 32),
      child: col(list, 9),
    ),
  ),
);
Widget page(
  BuildContext c,
  String title,
  List<Widget> list, {
  Widget? bottom,
  Widget? extra,
}) => Scaffold(
  appBar: AppBar(
    backgroundColor: Theme.of(c).scaffoldBackgroundColor,
    scrolledUnderElevation: 0,
    titleSpacing: 0,
    title: fit(t(title, 19, c.ink, 800)),
    actions: [?extra, badge(c), gap(16)],
  ),
  body: SafeArea(child: scroll(c, list, max: 780)),
  bottomNavigationBar: bottom == null
      ? null
      : SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: bottom,
              ),
            ),
          ),
        ),
);
Widget empty(BuildContext c, String label) =>
    box(c, [Center(child: t(label, 14, c.muted))], pad: 24);
Widget eye(BuildContext c, [Color? color]) => icon(
  c.d.hidden ? LucideIcons.eyeOff : LucideIcons.eye,
  c.d.hidden ? 'Afficher les montants' : 'Masquer les montants',
  c.d.toggle,
  color,
);
Widget note(BuildContext c) =>
    Center(child: t('Simulation locale • Aucun ordre réel', 12, c.muted, 600));

Widget signature(
  BuildContext c,
  Widget child, {
  bool joined = false,
  bool pattern = true,
  double inset = 18,
}) => joined ? child : box(c, [child], pad: inset);

Widget tileIcon(BuildContext c, IconData icon, {double size = 32}) => Container(
  width: size,
  height: size,
  alignment: Alignment.center,
  decoration: BoxDecoration(
    color: c.paper,
    borderRadius: rad(9),
    boxShadow: const [
      BoxShadow(color: Color(0x11000000), blurRadius: 9, offset: Offset(0, 3)),
    ],
  ),
  child: Icon(icon, size: size * .51, color: c.ink),
);
Widget valueText(
  int value, {
  bool hidden = false,
  double size = 35,
  Color ink = navy,
  Color currency = Colors.grey,
}) => fit(
  hidden
      ? t('••••••', size, ink, 800)
      : Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: numF(value),
                style: TextStyle(
                  color: ink,
                  fontSize: size,
                  fontWeight: FontWeight.w800,
                  fontVariations: const [FontVariation('wght', 800)],
                  fontFeatures: const [FontFeature.tabularFigures()],
                  letterSpacing: -1.1,
                ),
              ),
              TextSpan(
                text: ' FCFA',
                style: TextStyle(
                  color: currency,
                  fontSize: size * .49,
                  fontWeight: FontWeight.w700,
                  wordSpacing: 3,
                ),
              ),
            ],
          ),
        ),
);

Widget metric(
  BuildContext c,
  String label,
  String value, {
  bool onBlue = false,
  Color? ink,
  bool right = false,
  IconData? symbol,
  double size = 16,
}) {
  final alignment = right ? Alignment.centerRight : Alignment.centerLeft;
  return MergeSemantics(
    child: col([
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (symbol != null) ...[
              Icon(symbol, size: 14, color: ink ?? c.muted),
              gap(5),
            ],
            t(label, 12.5, c.muted, 600),
          ],
        ),
      ),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: t(value, size, ink ?? c.ink, 800),
      ),
    ], 4),
  );
}

Widget joinedCard(BuildContext c, Widget top, Widget bottom) => Container(
  decoration: BoxDecoration(
    color: c.paper,
    borderRadius: rad(15),
    boxShadow: const [
      BoxShadow(color: Color(0x05000000), blurRadius: 18, offset: Offset(0, 5)),
    ],
  ),
  child: col([
    signature(c, top, joined: true, inset: 0),
    Padding(padding: const EdgeInsets.fromLTRB(17, 14, 17, 17), child: bottom),
  ]),
);

Widget subhead(BuildContext c, String title, {String? aside}) => row(
  t(title, 18, c.ink, 800),
  aside == null ? const SizedBox.shrink() : t(aside, 12, c.muted, 600),
);
