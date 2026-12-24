part of 'main.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  late Demo demo;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    demo = context.d;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s != AppLifecycleState.resumed && demo.autoHide && !demo.hidden)
      demo.toggle();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final i = demo.tab;
    return PopScope(
      canPop: i == 0,
      onPopInvokedWithResult: (ok, _) {
        if (!ok) demo.go(0);
      },
      child: Scaffold(
        drawer: const CGFDrawer(),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Center(
                child: Container(
                  constraints: BoxConstraints(maxWidth: c.wide ? 1200 : 620),
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 9),
                  child: Row(
                    children: [
                      Builder(
                        builder: (context) => Tooltip(
                          message: 'Ouvrir le menu',
                          child: press(
                            tileIcon(context, LucideIcons.menu, size: 37),
                            () => Scaffold.of(context).openDrawer(),
                          ),
                        ),
                      ),
                      gap(7),
                      Tooltip(
                        message: 'Rechercher une valeur',
                        child: press(
                          tileIcon(c, LucideIcons.listFilter, size: 37),
                          () async {
                            final stock = await pickStock(c, false);
                            if (c.mounted && stock != null)
                              c.open(StockPage(stock));
                          },
                        ),
                      ),
                      gap(10),
                      Expanded(
                        child: fit(
                          t(
                            [
                              'Bonjour, Aminata',
                              'Marché BRVM',
                              'Portefeuille',
                              'Mes ordres',
                              'Mon profil',
                            ][i],
                            17,
                            c.ink,
                            800,
                          ),
                        ),
                      ),
                      badge(c),
                      gap(6),
                      if (i == 1)
                        marketMenu(c)
                      else ...[
                        Stack(
                          children: [
                            Tooltip(
                              message: 'Notifications',
                              child: press(
                                tileIcon(c, LucideIcons.bell, size: 37),
                                () => notifications(c),
                              ),
                            ),
                            if (demo.unread)
                              const Positioned(
                                right: 8,
                                top: 7,
                                child: IgnorePointer(
                                  child: CircleAvatar(
                                    radius: 3.5,
                                    backgroundColor: red,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        gap(7),
                        Tooltip(
                          message: 'Mon profil',
                          child: press(
                            Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: c.dark
                                    ? c.chip
                                    : const Color(0xffe2dcd6),
                                borderRadius: rad(9),
                              ),
                              child: t('AD', 13, c.ink, 800),
                            ),
                            () => demo.go(4),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Expanded(
                child: [
                  const Home(),
                  const Market(),
                  const Account(),
                  const Orders(),
                  const Profile(),
                ][i],
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 540),
              padding: const EdgeInsets.fromLTRB(11, 6, 11, 12),
              child: Row(
                children: [
                  for (int j = 0; j < 5; j++)
                    Expanded(
                      flex: i == j ? 260 : 100,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Tooltip(
                          message: labels[j],
                          child: Semantics(
                            selected: i == j,
                            child: press(
                              Container(
                                height: 48,
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: c.paper,
                                  borderRadius: rad(40),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x0d000000),
                                      blurRadius: 14,
                                      offset: Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      flex: 42,
                                      child: Container(
                                        height: 42,
                                        width: 42,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: i == j
                                              ? c.ink
                                              : Colors.transparent,
                                        ),
                                        child: Icon(
                                          const [
                                            Icons.home_rounded,
                                            Icons.candlestick_chart_rounded,
                                            Icons
                                                .account_balance_wallet_rounded,
                                            Icons.receipt_long_rounded,
                                            Icons.person_rounded,
                                          ][j],
                                          size: 21,
                                          color: i == j ? c.paper : c.muted,
                                        ),
                                      ),
                                    ),
                                    if (i == j) ...[
                                      gap(5),
                                      Expanded(
                                        flex: 85,
                                        child: fit(
                                          t(labels[j], 13, c.ink, 800),
                                        ),
                                      ),
                                      gap(5),
                                    ],
                                  ],
                                ),
                              ),
                              () => demo.go(j),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
