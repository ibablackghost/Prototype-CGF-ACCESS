// Pages de profil et de gestion du compte de démonstration.
part of 'main.dart';

const reports = [
  'Relevé mensuel',
  'Relevé espèces',
  'Relevé titres',
  'Relevé trimestriel',
];

class CGFDrawer extends StatelessWidget {
  const CGFDrawer({super.key});

  @override
  Widget build(BuildContext c) {
    final d = c.d;
    void close() => Navigator.of(c).pop();
    void go(int tab) { close(); d.go(tab); }
    void open(Widget page) { close(); c.open(page); }
    Widget item(String label, IconData icon, VoidCallback action) => ListTile(
      leading: Icon(icon, color: c.link, size: 21),
      title: t(label, 14, c.ink, 700),
      onTap: action,
      dense: true,
      shape: RoundedRectangleBorder(borderRadius: rad(10)),
    );
    return Drawer(
      width: 330,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
          children: [
            Row(children: [
              Expanded(child: t('CGF Access', 22, c.ink, 800)),
              IconButton(onPressed: close, icon: const Icon(Icons.close)),
            ]),
            signature(c, col([
              Row(children: [
                CircleAvatar(backgroundColor: const Color(0xffdbe9ff), child: t('AD', 14, navy, 800)),
                gap(11),
                Expanded(child: col([
                  t('Aminata Diop', 15, c.ink, 800),
                  t('Compte-titres · DEMO-001', 12, c.muted, 600),
                ], 2)),
              ]),
              gap(10),
              row(t('Solde global', 12, c.muted, 600), t(d.money(d.total), 14, c.ink, 800)),
            ])),
            gap(10),
            item('Accueil', Icons.home_rounded, () => go(0)),
            item('Comptes', Icons.account_balance_wallet_rounded, () => go(2)),
            item('Portefeuille', Icons.pie_chart_rounded, () => go(2)),
            item('Marché BRVM', Icons.candlestick_chart_rounded, () => go(1)),
            item('Titres et obligations', Icons.layers_rounded, () => go(1)),
            item('Ordres', Icons.receipt_long_rounded, () => go(3)),
            item('Passage d’ordre', Icons.add_shopping_cart_rounded, () => go(1)),
            const Divider(),
            item('Historique et relevés', Icons.description_outlined, () => open(const Statements())),
            item('Notifications', Icons.notifications_none_rounded, () => notifications(c)),
            item('Alertes de cours', Icons.notifications_active_outlined, () => open(const Alerts())),
            item('Mes informations personnelles', Icons.person_outline_rounded, () => open(const Info(0))),
            item('Modifier mon mot de passe', Icons.lock_outline_rounded, () => open(const Info(1))),
            item('Centre d’aide', Icons.help_outline_rounded, () => open(const Info(2))),
            item('À propos de CGF Access', Icons.info_outline_rounded, () => open(const Info(2))),
          ],
        ),
      ),
    );
  }
}

void statements(BuildContext c) => c.open(const Statements());
void notifications(BuildContext c) {
  c.d
    ..unread = false
    ..update();
  c.open(const Inbox());
}

class Profile extends StatelessWidget {
  const Profile({super.key});
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    Widget setting(
      IconData icon,
      String label,
      bool value,
      ValueChanged<bool> set,
    ) => SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(icon, color: c.link, size: 21),
      title: t(label, 14, c.ink, 700),
      value: value,
      onChanged: (v) {
        set(v);
        d.update();
      },
    );
    final card = signature(
      c,
      col([
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xffdbe9ff),
                border: Border.all(color: c.ink, width: 2),
              ),
              child: t('AD', 20, navy, 800),
            ),
            gap(13),
            Expanded(
              child: col([
                t('Aminata Diop', 20, c.ink, 800),
                t('Compte-titres  ·  Libre', 13, c.muted, 600),
              ], 3),
            ),
            icon(
              LucideIcons.arrowUpRight,
              'Consulter mes informations',
              () => c.open(const Info(0)),
              c.ink,
            ),
          ],
        ),
        gap(16),
        const Divider(),
        gap(13),
        row(t('CGF Bourse', 13, c.ink, 800), t('DEMO-001', 13, c.muted, 700)),
      ]),
    );
    final account = box(c, [
      t('Mon compte', 17, c.ink, 800),
      gap(6),
      entries([
        line(
          c,
          'Mes relevés',
          () => statements(c),
          symbol: LucideIcons.fileText,
        ),
        line(
          c,
          'Notifications',
          () => notifications(c),
          symbol: LucideIcons.bell,
          end: d.unread ? pill('Non lu', c.sign(-1)) : null,
        ),
        line(
          c,
          'Alertes de cours',
          () => c.open(const Alerts()),
          symbol: LucideIcons.bellRing,
          sub: d.alerts.isEmpty
              ? null
              : '${d.alerts.length} seuil${d.alerts.length > 1 ? 's' : ''} enregistré${d.alerts.length > 1 ? 's' : ''}',
        ),
        line(
          c,
          'Informations personnelles',
          () => c.open(const Info(0)),
          symbol: LucideIcons.userCircle,
        ),
      ]),
    ], pad: 15);
    final settings = box(c, [
      t('Affichage et confidentialité', 17, c.ink, 800),
      gap(4),
      entries([
        setting(LucideIcons.moonStar, 'Mode sombre', d.dark, (v) => d.dark = v),
        setting(
          LucideIcons.eyeOff,
          'Masquer les montants',
          d.hidden,
          (v) => d.hidden = v,
        ),
        setting(
          LucideIcons.shieldCheck,
          'Masquage automatique en quittant l’app',
          d.autoHide,
          (v) => d.autoHide = v,
        ),
        line(
          c,
          'Mot de passe',
          () => c.open(const Info(1)),
          symbol: LucideIcons.lock,
        ),
      ]),
    ]);
    return scroll(c, [
      pair(
        c,
        col([card, account], 14),
        col([
          settings,
          box(c, [
            line(
              c,
              'À propos',
              () => c.open(const Info(2)),
              symbol: LucideIcons.info,
              sub: 'CGF Access  ·  2.4.0',
            ),
          ], pad: 11),
        ], 14),
      ),
      note(c),
    ], max: 1000);
  }
}

class Alerts extends StatelessWidget {
  const Alerts({super.key});
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    return page(c, 'Alertes de cours', [
      if (d.alerts.isEmpty)
        box(c, [
          Icon(LucideIcons.bellPlus, size: 38, color: c.link),
          Center(child: t('Aucune alerte enregistrée', 17, c.ink, 800)),
          t(
            'Choisissez une valeur et le cours à surveiller. Le seuil est conservé pendant cette session.',
            14,
            c.muted,
            600,
          ),
        ], space: 12)
      else
        box(c, [
          entries([
            for (final s in stocks.where((s) => d.alerts.containsKey(s.code)))
              line(
                c,
                s.name,
                () => c.open(AlertPage(s)),
                leading: stockMark(c, s),
                sub: d.alerts[s.code],
              ),
          ]),
        ]),
      action('Choisir un titre', () async {
        final next = await pickStock(c, false);
        if (c.mounted && next != null) c.open(AlertPage(next));
      }, symbol: LucideIcons.plus),
      t(
        'Les cours sont fictifs et fixes. Aucune notification externe ne sera envoyée.',
        13,
        c.muted,
        600,
      ),
    ]);
  }
}

class Info extends StatelessWidget {
  final int type;
  const Info(this.type, {super.key});
  @override
  Widget build(
    BuildContext c,
  ) => page(c, ['Informations personnelles', 'Mot de passe', 'À propos'][type], [
    if (type == 0)
      box(c, [
        subhead(c, 'Profil fictif', aside: 'DEMO-001'),
        gap(8),
        stat(c, 'Nom', 'Aminata Diop'),
        stat(c, 'Ville', 'Dakar, Sénégal'),
        stat(c, 'Compte', 'Titres • Libre'),
        stat(c, 'Identifiant', 'DEMO-001'),
        stat(c, 'Courriel', 'aminata@example.org'),
      ])
    else if (type == 1)
      box(c, [
        Icon(LucideIcons.shieldCheck, color: c.link, size: 36),
        t('Accès de démonstration', 18, c.ink, 800),
        t(
          'Cette version locale ne demande aucun mot de passe. Aucune modification de vos identifiants CGF Bourse n’est possible ici.',
          14,
          c.muted,
          600,
        ),
      ], space: 14)
    else
      box(c, [
        t('CGF Access', 23, c.ink, 800),
        t('CGF Bourse • Démo 2.4.0', 14, c.link),
        t(
          'Compte et données de marché fictifs, séance figée au 22 décembre 2026. Les ordres et les alertes restent sur cet appareil pendant la session. Aucun service de CGF Bourse ou de la BRVM n’est connecté.',
          14,
          c.muted,
          600,
        ),
        t(
          'Redémarrer la démo rétablit le portefeuille initial.',
          14,
          c.muted,
          600,
        ),
      ], space: 12),
    note(c),
  ]);
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    return page(c, 'Notifications', [
      subhead(c, 'Activité', aside: session),
      box(c, [
        entries([
          line(
            c,
            'Relevé mensuel disponible',
            () => statements(c),
            symbol: LucideIcons.fileText,
            sub: 'Décembre • Situation au 22 décembre',
          ),
          for (final e in d.alerts.entries)
            line(
              c,
              'Alerte enregistrée • ${e.key}',
              () =>
                  c.open(AlertPage(stocks.firstWhere((s) => s.code == e.key))),
              symbol: LucideIcons.bellRing,
              sub: e.value,
            ),
          for (final o in d.orders)
            line(
              c,
              '${o.side} ${o.stock.code} • ${o.status}',
              () => c.open(StockPage(o.stock)),
              sub: 'Limite ${d.money(o.limit)}   •   ${d.units(o.qty)} titres',
              symbol: LucideIcons.clipboardList,
            ),
        ]),
      ]),
      note(c),
    ]);
  }
}

class Statements extends StatelessWidget {
  const Statements({super.key});
  @override
  Widget build(BuildContext c) => page(c, 'Mes relevés', [
    signature(
      c,
      col([
        t('Compte-titres  ·  DEMO-001', 13, c.muted),
        t('Mes documents', 23, c.ink, 800),
        t('Situation au $session', 13, c.muted, 600),
      ], 6),
    ),
    box(c, [
      entries([
        for (int i = 0; i < reports.length; i++)
          line(
            c,
            reports[i],
            () => c.open(Statement(i)),
            symbol: const [
              LucideIcons.fileText,
              LucideIcons.wallet,
              LucideIcons.layers,
              LucideIcons.fileBarChart,
            ][i],
            sub: i == 3
                ? '4ᵉ trimestre 2026 • En cours'
                : 'Décembre 2026 • En cours',
          ),
      ]),
    ]),
    note(c),
  ]);
}

class Statement extends StatelessWidget {
  final int type;
  const Statement(this.type, {super.key});
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    return page(c, reports[type], [
      row(
        t(
          type == 3 ? '01/10 au 22/12/2026' : '01/12 au 22/12/2026',
          16,
          c.ink,
          800,
        ),
        eye(c),
      ),
      if (type != 2) ...[
        funds(c),
        box(c, [
          t('Mouvements espèces', 17, c.ink, 800),
          stat(c, 'Solde initial', d.money(d.cash + 218000 - d.dividends)),
          stat(c, 'Dividendes', d.money(d.dividends)),
          stat(c, 'Achat SNTS', d.money(-218000)),
          stat(c, 'Solde final', d.money(d.cash)),
        ]),
      ],
      if (type != 1) positions(c),
      if (type == 0 || type == 3)
        box(c, [
          stat(c, 'Total général', d.money(d.total)),
          stat(c, 'Résultat latent', d.money(d.gain)),
        ]),
      t('Aperçu fictif sans valeur de justificatif.', 13, c.muted, 600),
    ]);
  }
}
