part of 'main.dart';

class Ring extends CustomPainter {
  final List<double> shares;
  Ring(this.shares);
  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(8);
    double angle = -math.pi * .5;
    for (int i = 0; i < shares.length; i++) {
      final sweep = shares[i] * 2 * math.pi;
      canvas.drawArc(
        rect,
        angle + .022,
        sweep - .044,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..color = accent[i],
      );
      angle += sweep;
    }
  }

  @override
  bool shouldRepaint(Ring old) => false;
}

Widget funds(BuildContext c) {
  final d = c.d;
  return box(c, [
    row(
      t('Liquidités', 18, c.ink, 800),
      Icon(LucideIcons.wallet2, color: c.link, size: 20),
    ),
    gap(6),
    stat(c, 'Disponible', d.money(d.free), d.hidden ? c.ink : c.sign(1)),
    if (!d.hidden)
      ClipRRect(
        borderRadius: rad(6),
        child: LinearProgressIndicator(
          value: d.free / d.cash,
          backgroundColor: const Color(0xfff3b472),
          color: c.sign(1),
          minHeight: 5,
        ),
      ),
    stat(c, 'Réservée', d.money(d.reserved)),
    stat(c, 'Totale', d.money(d.cash)),
    const Divider(),
    stat(c, 'Titres', d.money(d.assets)),
    stat(c, 'Total général', d.money(d.total), c.link),
  ]);
}

Widget positions(BuildContext c) {
  final d = c.d;
  return box(c, [
    heading(c, 'Positions', 'Résultats', () => c.open(const Results())),
    entries([
      for (final s in d.owned)
        press(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                stockMark(c, s, 34),
                gap(9),
                Expanded(
                  child: col([
                    fit(t(s.name, 14, c.ink, 800)),
                    fit(
                      t(
                        '${d.units(s.qty)} × ${fcfa(s.price)}',
                        12,
                        c.muted,
                        600,
                      ),
                    ),
                  ], 2),
                ),
                gap(6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      fit(t(d.money(s.value), 14, c.ink, 800)),
                      t(pct(s.change), 12, c.sign(s.change)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          () => c.open(StockPage(s)),
        ),
    ]),
  ]);
}

class Account extends StatefulWidget {
  const Account({super.key});
  @override
  State<Account> createState() => _AccountState();
}

class _AccountState extends State<Account> {
  int period = 1;
  bool latent = false;
  @override
  Widget build(BuildContext c) {
    final d = c.d, items = d.owned.toList();
    final shares = items.map((s) => s.value / d.assets).toList();
    final overview = joinedCard(
      c,
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 4, 12, 17),
        child: col([
          row(t('Valeur totale du compte', 14, c.muted, 600), eye(c, c.ink)),
          valueText(d.total, ink: c.ink, currency: c.muted, hidden: d.hidden),
          gap(15),
          duo(
            metric(
              c,
              'Plus-value latente',
              '${!d.hidden && d.gain > 0 ? '+' : ''}${d.money(d.gain)}',
              onBlue: true,
              ink: d.hidden ? c.ink : c.sign(1),
            ),
            metric(c, 'Dividendes reçus', d.money(d.dividends), onBlue: true),
          ),
        ]),
      ),
      Row(
        children: [
          SizedBox.square(
            dimension: c.wide ? 101 : 86,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(child: CustomPaint(painter: Ring(shares))),
                col([
                  Center(child: t('${items.length}', 17, c.ink, 800)),
                  Center(child: t('titres', 11, c.muted, 600)),
                ]),
              ],
            ),
          ),
          gap(16),
          Expanded(
            child: col([
              t('Répartition des titres', 13, c.ink, 800),
              for (int i = 0; i < items.length; i++)
                Row(
                  children: [
                    Icon(Icons.circle, size: 9, color: accent[i]),
                    gap(6),
                    Expanded(child: fit(t(items[i].code, 12, c.muted))),
                    fit(
                      t(
                        d.hidden ? '••••' : '${dec(shares[i] * 100)} %',
                        12,
                        c.ink,
                        800,
                      ),
                    ),
                  ],
                ),
            ], 5),
          ),
        ],
      ),
    );
    final assets = box(c, [
      heading(c, 'Positions', 'Résultats', () => c.open(const Results())),
      tabs(
        c,
        ['Cours du jour', 'Gains latents'],
        latent ? 1 : 0,
        (v) => setState(() => latent = v == 1),
      ),
      gap(5),
      entries([
        for (final s in items)
          press(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  stockMark(c, s, 35),
                  gap(9),
                  Expanded(
                    child: col([
                      fit(t(s.name, 14, c.ink, 800)),
                      fit(
                        t(
                          '${d.units(s.qty)} × ${fcfa(s.price)}',
                          12,
                          c.muted,
                          600,
                        ),
                      ),
                    ], 3),
                  ),
                  gap(7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        fit(t(d.money(s.value), 14, c.ink, 800)),
                        gap(3),
                        if (latent)
                          fit(
                            t(
                              '${!d.hidden && s.gain > 0 ? '+' : ''}${d.money(s.gain)}',
                              12,
                              d.hidden ? c.muted : c.sign(s.gain),
                              800,
                            ),
                          )
                        else
                          t(pct(s.change), 12, c.sign(s.change), 800),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            () => c.open(StockPage(s)),
          ),
      ]),
    ], pad: 13);
    final comparison = box(c, [
      t('Compte et BRVM Composite', 17, c.ink, 800),
      t('Variation depuis le début de la période', 12, c.muted, 600),
      Plot(
        [1.14, 2.08, 14.26][period],
        405,
        periods[period],
        compare: periodChange(1.24, periods[period], 349),
      ),
      tabs(c, periods, period, (x) => setState(() => period = x)),
    ], space: 12);
    return scroll(c, [
      pair(
        c,
        col([overview, if (!c.wide) assets, funds(c)], 14),
        col([if (c.wide) assets, comparison], 14),
      ),
      note(c),
    ]);
  }
}

class Results extends StatelessWidget {
  const Results({super.key});
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    return page(c, 'Résultats', [
      box(c, [
        row(t('Plus-value latente', 15, c.muted), eye(c)),
        row(
          fit(t(d.money(d.gain), 25, d.hidden ? c.ink : c.sign(d.gain), 800)),
          d.hidden
              ? const SizedBox.shrink()
              : delta(c, 100 * d.gain / (d.assets - d.gain)),
        ),
        gap(8),
        t(
          'Écart entre la valeur des titres et leur coût d’acquisition, hors dividendes.',
          13,
          c.muted,
          600,
        ),
      ]),
      for (final s in d.owned)
        box(c, [
          row(
            Row(
              children: [
                stockMark(c, s, 30),
                gap(8),
                Expanded(child: fit(t(s.name, 16, c.ink, 800))),
              ],
            ),
            d.hidden
                ? const SizedBox.shrink()
                : delta(c, 100 * s.gain / (s.cost * s.qty)),
          ),
          stat(c, 'Prix de revient', d.money(s.cost * s.qty)),
          stat(c, 'Valorisation', d.money(s.value)),
          stat(c, 'Résultat latent', d.money(s.gain), c.sign(s.gain)),
        ]),
    ]);
  }
}
