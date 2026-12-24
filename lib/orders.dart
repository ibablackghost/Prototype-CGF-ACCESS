part of 'main.dart';

class Orders extends StatefulWidget {
  const Orders({super.key});
  @override
  State<Orders> createState() => _OrdersState();
}

class _OrdersState extends State<Orders> {
  int filter = 0;
  @override
  Widget build(BuildContext c) => scroll(c, [
    signature(
      c,
      col([
        row(t('Disponible à l’achat', 14, c.muted, 600), eye(c, c.ink)),
        valueText(
          c.d.free,
          ink: c.ink,
          currency: c.muted,
          hidden: c.d.hidden,
          size: 32,
        ),
        gap(13),
        duo(
          metric(
            c,
            'Liquidités réservées',
            c.d.money(c.d.reserved),
            onBlue: true,
          ),
          metric(
            c,
            'Ordres en attente',
            '${c.d.waiting.length}',
            right: true,
            onBlue: true,
          ),
        ),
        gap(15),
        action(
          'Passer un ordre',
          () => c.open(const Ticket()),
          symbol: LucideIcons.plus,
          soft: false,
        ),
      ]),
      inset: 16,
    ),
    tabs(
      c,
      ['Tous', 'En cours', 'Terminés'],
      filter,
      (i) => setState(() => filter = i),
    ),
    tradeList(
      c,
      c.d.orders.where(
        (o) => filter == 0 || (o.status == pending) == (filter == 1),
      ),
    ),
    note(c),
  ], max: 760);
}

Future<void> requestCancel(BuildContext c, Trade o) async {
  final d = c.d;
  final ok = await showDialog<bool>(
    context: c,
    builder: (c) => AlertDialog(
      title: t('Annuler cet ordre ?', 19, c.ink, 800),
      content: t(
        o.buy
            ? 'Les liquidités réservées seront libérées.'
            : 'Les titres réservés seront libérés.',
        14,
        c.muted,
        600,
      ),
      actions: [
        TextButton(onPressed: c.back, child: t('Conserver')),
        TextButton(
          onPressed: () => Navigator.pop(c, true),
          child: t('Confirmer l’annulation', 14, c.sign(-1)),
        ),
      ],
    ),
  );
  if (ok == true) d.cancel(o);
}

Widget tradeList(BuildContext c, Iterable<Trade> list) {
  final d = c.d;
  if (list.isEmpty) return empty(c, 'Aucun ordre pour cette sélection');
  return col([
    for (final o in list)
      box(c, [
        Row(
          children: [
            stockMark(c, o.stock),
            gap(10),
            Expanded(
              child: col([
                t(o.stock.name, 15, c.ink, 800),
                t(
                  '${o.side}  •  ${o.stock.code}',
                  12,
                  c.sign(o.buy ? 1 : -1),
                  700,
                ),
              ], 2),
            ),
            gap(5),
            pill(
              o.status,
              o.status == executed
                  ? c.sign(1)
                  : o.status == pending
                  ? c.link
                  : c.muted,
            ),
          ],
        ),
        gap(12),
        const Divider(),
        gap(11),
        duo(
          col([
            t('Quantité × limite', 12, c.muted, 600),
            fit(t('${d.units(o.qty)} × ${d.money(o.limit)}', 13, c.ink, 700)),
          ], 3),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              t(session, 12, c.muted, 600),
              gap(3),
              fit(t(d.money(o.total), 16, c.ink, 800)),
            ],
          ),
        ),
        if (o.status == pending)
          TextButton.icon(
            icon: Icon(LucideIcons.xCircle, size: 17, color: c.sign(-1)),
            onPressed: () => requestCancel(c, o),
            label: t('Annuler l’ordre', 14, c.sign(-1), 800),
          ),
      ]),
  ], 12);
}

class Ticket extends StatefulWidget {
  final Stock? stock;
  final bool buy;
  const Ticket({super.key, this.stock, this.buy = true});
  @override
  State<Ticket> createState() => _TicketState();
}

class _TicketState extends State<Ticket> {
  late Stock s = widget.stock ?? stocks.first;
  late bool buy = widget.buy;
  final qty = TextEditingController();
  late final price = TextEditingController(text: numF(s.price));
  int step = 0;
  bool tried = false;
  @override
  void dispose() {
    qty.dispose();
    price.dispose();
    super.dispose();
  }

  void change(Stock next) {
    s = next;
    price.text = numF(s.price);
    qty.clear();
    tried = false;
  }

  Widget entry(
    BuildContext c,
    String label,
    TextEditingController ctr,
    int tick, {
    int? maximum,
  }) {
    void adjust(int delta) {
      final value = ((int.tryParse(ctr.text.replaceAll(' ', '')) ?? 0) + delta)
          .clamp(0, 999999999);
      setState(
        () => ctr.text = maximum == null ? numF(value) : value.toString(),
      );
    }

    return col([
      row(
        t(label, 13, c.muted),
        maximum != null && maximum > 0 && !c.d.hidden
            ? press(
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 5,
                  ),
                  child: t('Max. ${numF(maximum)}', 13, c.link, 800),
                ),
                () => setState(() => ctr.text = maximum.toString()),
              )
            : const SizedBox.shrink(),
      ),
      gap(6),
      TextField(
        controller: ctr,
        scrollPadding: const EdgeInsets.only(bottom: 95),
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(9),
          if (maximum == null)
            TextInputFormatter.withFunction((oldValue, newValue) {
              if (newValue.text.isEmpty) return newValue;
              final next = numF(int.parse(newValue.text));
              final left =
                  newValue.text.length - newValue.selection.extentOffset;
              var pos = next.length;
              for (int i = 0; i < left && pos > 0;) {
                if (next[--pos] != ' ') i++;
              }
              return TextEditingValue(
                text: next,
                selection: TextSelection.collapsed(offset: pos),
              );
            }),
        ],
        textInputAction: maximum == null
            ? TextInputAction.done
            : TextInputAction.next,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: c.ink,
        ),
        decoration: InputDecoration(
          fillColor: Theme.of(c).scaffoldBackgroundColor,
          hintText: '0',
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
          prefixIcon: icon(
            LucideIcons.minus,
            'Diminuer • $label',
            () => adjust(-tick),
            c.link,
          ),
          suffixIcon: icon(
            LucideIcons.plus,
            'Augmenter • $label',
            () => adjust(tick),
            c.link,
          ),
        ),
        onChanged: (_) => setState(() {}),
      ),
    ]);
  }

  @override
  Widget build(BuildContext c) {
    final d = c.d,
        o = Trade(
          s,
          buy,
          int.tryParse(qty.text) ?? 0,
          int.tryParse(price.text.replaceAll(' ', '')) ?? 0,
        );
    final error = d.error(o);
    final amount = error == null || step == 2 ? d.money(o.total) : '—';
    final capacity = buy
        ? (o.limit > 0 ? d.free ~/ o.limit : 0)
        : d.available(s);
    final remaining = buy
        ? d.free - (step == 2 ? 0 : o.total)
        : d.available(s) - (step == 2 ? 0 : o.qty);
    final after = step != 2 && error != null
        ? '—'
        : buy
        ? d.money(remaining)
        : d.units(remaining);
    void next() {
      FocusScope.of(c).unfocus();
      if (step == 2) {
        d.go(3);
        Navigator.of(c).popUntil((r) => r.isFirst);
        return;
      }
      final trade = Trade(
        s,
        buy,
        int.tryParse(qty.text) ?? 0,
        int.tryParse(price.text.replaceAll(' ', '')) ?? 0,
      );
      if (d.error(trade) != null) {
        setState(() {
          tried = true;
          step = 0;
        });
        return;
      }
      if (step == 1 && !d.submit(trade)) return;
      setState(() => step++);
    }

    final impact = signature(
      c,
      col([
        row(t('Montant brut', 14, c.muted, 600), pill(o.side, c.ink, c.chip)),
        gap(2),
        fit(t(amount, 26, c.ink, 800)),
        gap(10),
        const Divider(),
        gap(10),
        row(
          t(
            buy ? 'Disponible après réservation' : 'Titres restants',
            12,
            c.muted,
            600,
          ),
          t(after, 14, c.sign(1), 800),
        ),
      ]),
      inset: 16,
    );
    final stage = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (int i = 0; i < 3; i++) ...[
          if (i != 0)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                color: i <= step ? c.link : c.chip,
              ),
            ),
          Flexible(
            flex: 4,
            child: fit(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: i < step
                        ? green
                        : i == step
                        ? navy
                        : c.chip,
                    child: i < step
                        ? const Icon(LucideIcons.check, color: white, size: 15)
                        : t('${i + 1}', 12, i == step ? white : c.muted, 800),
                  ),
                  gap(5),
                  t(
                    ['Saisie', 'Vérification', 'Confirmation'][i],
                    12,
                    i == step ? c.ink : c.muted,
                    700,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
    return page(
      c,
      ['Passer un ordre', 'Récapitulatif', 'Confirmation'][step],
      [
        stage,
        if (step == 0) ...[
          tabs(
            c,
            ['Achat', 'Vente'],
            buy ? 0 : 1,
            (i) => setState(() {
              if (buy == (i == 0)) return;
              buy = i == 0;
              change(!buy && s.qty == 0 ? d.owned.first : s);
            }),
          ),
          box(c, [
            line(
              c,
              s.name,
              leading: stockMark(c, s),
              () async {
                final pick = await pickStock(c, !buy);
                if (pick != null && mounted) setState(() => change(pick));
              },
              sub: '${s.code}   ·   ${fcfa(s.price)}',
              end: Icon(LucideIcons.chevronsUpDown, color: c.link),
            ),
            const Divider(),
            stat(
              c,
              buy ? 'Liquidités disponibles' : 'Titres disponibles',
              buy ? d.money(d.free) : d.units(d.available(s)),
              c.link,
            ),
            entry(c, 'Quantité', qty, 1, maximum: capacity),
            gap(12),
            entry(c, 'Cours limite (FCFA)', price, Book(s).step),
            if (tried && error != null) ...[
              gap(9),
              Semantics(liveRegion: true, child: t(error, 14, c.sign(-1))),
            ],
            gap(13),
            row(
              t('Validité', 13, c.muted, 600),
              t('Jour  ·  $session', 13, c.ink, 700),
            ),
          ], pad: 14),
          impact,
        ] else ...[
          if (step == 2)
            box(c, [
              Center(
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: c.sign(1).withValues(alpha: .1),
                  child: Icon(
                    LucideIcons.checkCheck,
                    size: 30,
                    color: c.sign(1),
                  ),
                ),
              ),
              Center(child: t('Ordre simulé', 22, c.ink, 800)),
              t(
                'En attente. ${buy ? 'Les liquidités sont réservées.' : 'Les titres sont réservés.'} Vous pouvez annuler cet ordre dans Mes ordres.',
                14,
                c.muted,
                600,
              ),
            ], space: 9),
          box(c, [
            Row(
              children: [
                stockMark(c, s),
                gap(9),
                Expanded(
                  child: col([
                    t(s.name, 17, c.ink, 800),
                    t(s.code, 12, c.muted),
                  ]),
                ),
                pill(o.side, c.sign(buy ? 1 : -1)),
              ],
            ),
            gap(13),
            const Divider(),
            gap(6),
            stat(c, 'Quantité', d.units(o.qty)),
            stat(c, 'Cours limite', d.money(o.limit)),
            stat(c, 'Validité', 'Jour • $session'),
          ]),
          impact,
          if (step == 1)
            action(
              'Modifier',
              () => setState(() => step = 0),
              soft: true,
              symbol: LucideIcons.pencil,
            ),
        ],
        t('Simulation sans frais ni transmission à la BRVM.', 12, c.muted, 600),
      ],
      extra: eye(c),
      bottom: action(
        [
          'Vérifier l’ordre',
          'Confirmer la simulation',
          'Voir mes ordres',
        ][step],
        next,
        symbol: step == 1 ? LucideIcons.check : LucideIcons.arrowRight,
      ),
    );
  }
}
