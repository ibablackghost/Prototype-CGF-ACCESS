part of 'main.dart';

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(c)
          ? Duration.zero
          : const Duration(milliseconds: 960),
      builder: (c, p, _) {
        Widget reveal(double start, Widget child) {
          final f = Curves.easeOutCubic.transform(
            ((p - start) / .56).clamp(0, 1),
          );
          return Opacity(
            opacity: f,
            child: Transform.translate(
              offset: Offset(0, (1 - f) * 12),
              child: child,
            ),
          );
        }

        final activity = box(c, [
          heading(c, 'Ordres récents', 'Voir', () => d.go(3)),
          entries([
            for (final o in d.orders.take(2))
              line(
                c,
                '${o.side} · ${o.stock.code}',
                () => d.go(3),
                sub: d.hidden
                    ? 'Opération simulée'
                    : '${d.units(o.qty)} × ${fcfa(o.limit)}',
                end: pill(
                  o.status,
                  o.status == executed
                      ? c.sign(1)
                      : o.status == pending
                      ? c.link
                      : c.muted,
                ),
              ),
          ]),
        ], pad: 13);
        final main = col([
          reveal(0, Balance(progress: Curves.easeOutCubic.transform(p))),
          reveal(
            .18,
            duo(
              action(
                'Passer un ordre',
                () => c.open(const Ticket()),
                symbol: LucideIcons.arrowLeftRight,
              ),
              action(
                'Mes relevés',
                () => statements(c),
                symbol: LucideIcons.fileText,
                soft: true,
              ),
            ),
          ),
          if (c.wide) reveal(.34, activity),
        ], 12);
        final market = col([
          heading(c, 'Marché BRVM', 'Tout voir', () => d.go(1)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < 3; i++) ...[
                if (i != 0) gap(8),
                Expanded(child: miniIndex(c, i)),
              ],
            ],
          ),
          gap(14),
          const _Watchlist(),
        ]);
        return scroll(c, [
          pair(c, main, reveal(.38, market)),
          if (!c.wide) reveal(.43, activity),
          reveal(.44, note(c)),
        ]);
      },
    );
  }
}

Widget miniIndex(BuildContext c, int i) {
  final a = indices[i];
  return Semantics(
    label: a.$1,
    child: press(
      Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.paper,
          borderRadius: rad(18),
          border: Border.all(color: Theme.of(c).dividerColor),
        ),
        child: col([
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 12, 9, 0),
            child: col([
              fit(t(['Composite', 'BRVM 30', 'Prestige'][i], 12, c.muted, 700)),
              gap(3),
              fit(t(dec(a.$2), 18, c.ink, 800)),
              gap(1),
              fit(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      a.$3 > 0
                          ? LucideIcons.trendingUp
                          : LucideIcons.trendingDown,
                      size: 13,
                      color: c.sign(a.$3),
                    ),
                    gap(4),
                    t(pct(a.$3), 12, c.sign(a.$3), 800),
                  ],
                ),
              ),
            ]),
          ),
          gap(6),
          SizedBox(
            height: 31,
            child: CustomPaint(
              painter: CurvePaint(
                marketSeries(a.$3, a.$2.round()),
                c.sign(a.$3),
                mini: true,
              ),
            ),
          ),
        ]),
      ),
      () => c.open(IndexPage(a, '1J')),
    ),
  );
}

class Balance extends StatelessWidget {
  final double progress;
  const Balance({super.key, required this.progress});
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    Widget title(IconData i, String text) => Row(
      children: [
        tileIcon(c, i, size: 29),
        gap(7),
        Expanded(child: fit(t(text, 13, c.muted, 600))),
      ],
    );
    Widget card(IconData i, String name, int amount, String foot, num pc) =>
        press(
          box(c, [
            title(i, name),
            gap(12),
            fit(t(d.money((amount * progress).round()), 18, c.ink, 800)),
            gap(5),
            fit(
              Row(
                children: [
                  if (!d.hidden) ...[
                    Icon(
                      name == 'Portefeuille'
                          ? LucideIcons.pieChart
                          : LucideIcons.arrowUpCircle,
                      size: 13,
                      color: c.sign(1),
                    ),
                    gap(4),
                    t('${dec(pc)} %', 11, c.sign(1)),
                  ],
                  gap(8),
                  t(foot, 11, c.muted, 500),
                ],
              ),
            ),
          ], pad: 11),
          () => d.go(2),
        );
    return col([
      Row(
        children: [
          Expanded(
            child: card(
              LucideIcons.wallet,
              'Total du compte',
              d.total,
              'ce jour',
              1.14,
            ),
          ),
          gap(7),
          Expanded(
            child: card(
              LucideIcons.briefcase,
              'Portefeuille',
              d.assets,
              'du compte',
              100 * d.assets / d.total,
            ),
          ),
        ],
      ),
      box(c, [
        row(
          title(LucideIcons.creditCard, 'Liquidités totales'),
          SizedBox(height: 31, child: eye(c, c.muted)),
        ),
        gap(5),
        t(d.money(d.cash), 20, c.ink, 800),
        gap(6),
        duo(
          metric(
            c,
            'Disponibles',
            d.money(d.free),
            size: 14,
            ink: d.hidden ? c.ink : c.sign(1),
          ),
          metric(c, 'Réservées', d.money(d.reserved), size: 14, right: true),
        ),
        if (d.waiting.isNotEmpty)
          line(
            c,
            '${d.waiting.length} ordre${d.waiting.length > 1 ? 's' : ''} en attente',
            () => d.go(3),
          ),
      ], pad: 11),
      const _Comparison(),
      box(c, [
        row(
          title(LucideIcons.layers, 'Répartition du compte'),
          SizedBox(
            height: 31,
            child: icon(
              LucideIcons.moreHorizontal,
              'Ouvrir le portefeuille',
              () => d.go(2),
              c.muted,
            ),
          ),
        ),
        gap(12),
        row(
          fit(
            t(
              d.hidden
                  ? 'Titres'
                  : 'Titres   ${dec(100 * d.assets / d.total)} %',
              14,
              c.ink,
            ),
          ),
          t(
            d.hidden ? 'Espèces' : 'Espèces   ${dec(100 * d.cash / d.total)} %',
            13,
            c.muted,
          ),
        ),
        gap(10),
        ClipRRect(
          borderRadius: rad(20),
          child: LinearProgressIndicator(
            value: d.hidden ? 0 : d.assets / d.total,
            color: const Color(0xff9189f5),
            backgroundColor: c.chip,
            minHeight: 12,
          ),
        ),
      ], pad: 12),
    ], 8);
  }
}

class _Comparison extends StatefulWidget {
  const _Comparison();
  @override
  State<_Comparison> createState() => _ComparisonState();
}

class _ComparisonState extends State<_Comparison> {
  int index = 0;
  double x = .40;
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    final b = indices[index];
    final a = marketSeries(2.08, 405, '1M'),
        other = marketSeries(
          periodChange(b.$3, '1M', b.$2.round()),
          b.$2.round(),
          '1M',
        );
    final k = (x * (a.length - 1)).round();
    const purple = Color(0xff9483ef), teal = Color(0xff20b793);
    return box(c, [
      row(
        t('Performance', 15, c.ink, 700),
        PopupMenuButton<int>(
          tooltip: 'Indice de comparaison',
          onSelected: (v) => setState(() => index = v),
          itemBuilder: (c) => [
            for (int j = 0; j < 3; j++)
              PopupMenuItem(value: j, child: t(indices[j].$1)),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
            decoration: BoxDecoration(color: c.chip, borderRadius: rad(8)),
            child: Row(
              children: [
                t(b.$1, 11, c.ink, 600),
                gap(6),
                Icon(LucideIcons.chevronDown, size: 13, color: c.ink),
              ],
            ),
          ),
        ),
      ),
      gap(11),
      press(
        col([
          t('${d.hidden ? '' : '+'}${d.money(d.gain)}', 21, c.ink, 800),
          gap(4),
          Row(
            children: [
              if (!d.hidden) ...[
                Icon(LucideIcons.arrowUpCircle, size: 14, color: c.sign(1)),
                gap(4),
                t(pct(100 * d.gain / (d.assets - d.gain)), 12, c.sign(1)),
                gap(10),
              ],
              t('Plus-value latente', 12, c.muted, 600),
            ],
          ),
        ]),
        () => c.open(const Results()),
      ),
      gap(9),
      LayoutBuilder(
        builder: (c, r) {
          final w = r.maxWidth;
          void move(Offset pos) =>
              setState(() => x = ((pos.dx - 26) / (w - 32)).clamp(0, 1));
          return Semantics(
            label: 'Compte ${pct(a[k])}, ${b.$1} ${pct(other[k])}',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (e) => move(e.localPosition),
              onHorizontalDragUpdate: (e) => move(e.localPosition),
              child: SizedBox(
                height: 145,
                child: CustomPaint(
                  painter: _Dual(a, other, k, c.muted, c.dark),
                ),
              ),
            ),
          );
        },
      ),
      gap(6),
      Wrap(
        spacing: 17,
        runSpacing: 4,
        children: [
          for (final item in [('Compte', purple, a[k]), (b.$1, teal, other[k])])
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, color: item.$2, size: 8),
                gap(4),
                t('${item.$1}  ${pct(item.$3)}', 11, c.muted, 700),
              ],
            ),
        ],
      ),
    ], pad: 12);
  }
}

class _Dual extends CustomPainter {
  final List<double> a, b;
  final int k;
  final Color muted;
  final bool dark;
  _Dual(this.a, this.b, this.k, this.muted, this.dark);
  @override
  void paint(Canvas c, Size z) {
    final w = z.width, h = z.height - 22;
    final lo = [...a, ...b].reduce(math.min).floor(),
        hi = [...a, ...b].reduce(math.max).ceil();
    Offset pt(int i, List<double> data) => Offset(
      26 + i * (w - 32) / (a.length - 1),
      h - (data[i] - lo) * (h - 38) / (hi - lo),
    );
    void label(String s, double x, double y, Color col, [double font = 9]) {
      final p = TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontFamily: 'Manrope',
            color: col,
            fontWeight: FontWeight.w600,
            fontSize: font,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      p.paint(
        c,
        Offset((x - p.width / 2).clamp(0, w - p.width), y - p.height / 2),
      );
    }

    for (int j = 0; j < 4; j++) {
      final y = h - (h - 38) * j / 3;
      c.drawLine(
        Offset(26, y),
        Offset(w, y),
        Paint()..color = muted.withValues(alpha: .08),
      );
      label(
        '${(lo + (hi - lo) * j / 3).toStringAsFixed(1).replaceAll('.', ',')}%',
        11,
        y,
        muted,
      );
    }
    for (int i = 0; i < 5; i++)
      label(stamp('1M', i / 4), 26 + (w - 40) * i / 4, h + 14, muted);
    final x = pt(k, a).dx;
    for (final pair in [
      (a, const Color(0xff9585ed)),
      (b, const Color(0xff25bf96)),
    ]) {
      final v = pair.$1;
      final path = Path()..moveTo(26, pt(0, v).dy);
      for (int i = 1; i < v.length; i++) {
        final f = pt(i - 1, v), l = pt(i, v);
        path.cubicTo(f.dx + 2, f.dy, l.dx - 2, l.dy, l.dx, l.dy);
      }
      c.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.85
          ..shader = LinearGradient(
            colors: [
              pair.$2.withValues(alpha: .28),
              pair.$2,
              pair.$2.withValues(alpha: .45),
            ],
            stops: [0, x / w, 1],
          ).createShader(Offset.zero & z),
      );
      c.drawCircle(pt(k, v), 4, Paint()..color = pair.$2);
    }
    final bx = x.clamp(43.0, w - 43);
    for (double y = 33; y < h; y += 4)
      c.drawLine(
        Offset(x, y),
        Offset(x, y + 2),
        Paint()..color = muted.withValues(alpha: .55),
      );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(bx - 43, 0, 86, 33),
        const Radius.circular(7),
      ),
      Paint()..color = dark ? white : navy,
    );
    label('Compte ${pct(a[k])}', bx, 9, dark ? navy : white, 10);
    label(stamp('1M', k / (a.length - 1)), bx, 23, dark ? navy : white);
  }

  @override
  bool shouldRepaint(_Dual old) => true;
}

class _Watchlist extends StatefulWidget {
  const _Watchlist();
  @override
  State<_Watchlist> createState() => _WatchState();
}

class _WatchState extends State<_Watchlist> {
  bool stars = false;
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    final items = stars
        ? stocks.where((s) => d.favorites.contains(s.code))
        : d.owned;
    return box(c, [
      Row(
        children: [
          for (final label in ['Mes titres', 'Favoris']) ...[
            press(
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: t(
                  label,
                  16,
                  (label == 'Favoris') == stars ? c.ink : c.muted,
                  (label == 'Favoris') == stars ? 800 : 600,
                ),
              ),
              () => setState(() => stars = label == 'Favoris'),
            ),
            gap(14),
          ],
          const Spacer(),
          icon(
            LucideIcons.arrowUpRight,
            stars ? 'Ouvrir le marché' : 'Ouvrir le portefeuille',
            () => d.go(stars ? 1 : 2),
            c.link,
          ),
        ],
      ),
      if (items.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: t(
            'Touchez une étoile dans le marché pour suivre une valeur.',
            14,
            c.muted,
            600,
          ),
        )
      else
        entries([for (final s in items) stockRow(c, s)]),
    ], pad: 13);
  }
}

Widget stockMark(BuildContext c, Stock s, [double size = 38]) {
  final idx = stocks.indexOf(s);
  final bg = [
    const Color(0xff087c75),
    const Color(0xfffa7208),
    const Color(0xff06834c),
    const Color(0xffba2542),
    const Color(0xff535fbe),
    const Color(0xff135c95),
    const Color(0xff7e5aa8),
  ][idx % 7];
  return ExcludeSemantics(
    child: Container(
      alignment: Alignment.center,
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: idx == 0
          ? const Icon(LucideIcons.radio, size: 22, color: white)
          : t(
              switch (s.code) {
                'BOAS' => 'BOA',
                'SIBC' => 'SIB',
                'ORAC' => 'O',
                _ => s.code.substring(0, 2),
              },
              idx == 1
                  ? 18
                  : idx < 4
                  ? 11
                  : 13,
              white,
              800,
            ),
    ),
  );
}

Widget stockRow(
  BuildContext c,
  Stock s, {
  bool favorite = false,
  bool volume = false,
}) => press(
  Padding(
    padding: const EdgeInsets.symmetric(vertical: 11),
    child: LayoutBuilder(
      builder: (c, b) => Row(
        children: [
          stockMark(c, s, 36),
          gap(9),
          Expanded(
            flex: 5,
            child: col([
              t(s.name, 14, c.ink, 800),
              t(s.code, 12, c.muted, 600),
            ], 2),
          ),
          if ((!favorite && b.maxWidth >= 270) || b.maxWidth >= 338) ...[
            gap(6),
            SizedBox(
              width: b.maxWidth > 400 ? 98 : 55,
              height: 28,
              child: CustomPaint(
                painter: CurvePaint(
                  marketSeries(s.change, s.price),
                  c.sign(s.change),
                  mini: true,
                ),
              ),
            ),
          ],
          gap(7),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                fit(t(fcfa(volume ? s.turnover : s.price), 14, c.ink, 800)),
                gap(2),
                t(pct(s.change), 12, c.sign(s.change), 700),
              ],
            ),
          ),
          if (favorite)
            SizedBox(
              width: 36,
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: 'Favori ${s.code}',
                onPressed: () => c.d.fav(s),
                icon: Icon(
                  c.d.favorites.contains(s.code)
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: 23,
                  color: c.d.favorites.contains(s.code)
                      ? const Color(0xfff1ac31)
                      : c.muted,
                ),
              ),
            ),
        ],
      ),
    ),
  ),
  () => c.open(StockPage(s)),
);
Widget indexRow(BuildContext c, Benchmark a, [String period = '1J']) => press(
  Padding(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
    child: Row(
      children: [
        Expanded(
          child: col([
            t(a.$1, 14, c.ink, 800),
            t('${dec(a.$2)} pts', 13, c.muted, 600),
          ], 3),
        ),
        gap(4),
        spark(c, a.$3, a.$2.round(), period),
        gap(12),
        delta(c, a.$3),
      ],
    ),
  ),
  () => c.open(IndexPage(indices.firstWhere((b) => b.$1 == a.$1), period)),
);
