import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/strings.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(builder: (context, state, _) {
      final T = kStrings[state.language]!;
      final lowStock = state.products.where((p) => p.stock < 20).toList();
      final recentTx = [...state.transactions]
        ..sort((a, b) => b.date.compareTo(a.date));
      final recent = recentTx.take(3).toList();

      return Scaffold(
        body: CustomScrollView(
          slivers: [
            // ── Hero Header ──────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1A1209), Color(0xFF3D2A0A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          T.appName,
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 2,
                            color: kAmberLight,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        LangSwitcher(
                          current: state.language,
                          onChanged: state.setLanguage,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      T.goodMorning,
                      style: const TextStyle(
                        fontFamily: 'Syne',
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: kWhite,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _HeroStat(
                            label: T.totalOutstanding,
                            value: fmtCurrency(state.totalOutstanding),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _HeroStat(
                            label: T.todaySales,
                            value: fmtCurrency(state.todaySales),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // ── Quick Actions ─────────────────────────────────────────
                  SectionTitle(T.quickActions),
                  Row(
                    children: [
                      Expanded(
                        child: _BigButton(
                          icon: '🚜',
                          title: T.providers,
                          subtitle:
                              '${state.providers.length} ${T.suppliers}',
                          color: kGreen,
                          onTap: () => Navigator.pushNamed(
                              context, '/list',
                              arguments: 'providers'),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _BigButton(
                          icon: '👥',
                          title: T.borrowers,
                          subtitle:
                              '${state.borrowers.where((b) => b.status == 'Active').length} ${T.active}',
                          color: kAmber,
                          onTap: () => Navigator.pushNamed(
                              context, '/list',
                              arguments: 'borrowers'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Overview ──────────────────────────────────────────────
                  SectionTitle(T.overview),
                  Row(
                    children: [
                      Expanded(
                          child: StatCard(
                              value: '${state.borrowers.length}',
                              label: T.borrowers)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: StatCard(
                              value: '${state.providers.length}',
                              label: T.providers)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: StatCard(
                              value: '${state.products.length}',
                              label: T.products)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Low Stock ─────────────────────────────────────────────
                  if (lowStock.isNotEmpty) ...[
                    SectionTitle(T.lowStockAlerts),
                    ...lowStock.map((p) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3DC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: const Color(0xFFFFD580)),
                          ),
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${p.name}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14)),
                              Text(
                                  '${p.stock} ${p.unit} ${T.leftText}',
                                  style: const TextStyle(
                                      color: kRed,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13)),
                            ],
                          ),
                        )),
                    const SizedBox(height: 20),
                  ],

                  // ── Recent Transactions ───────────────────────────────────
                  SectionTitle(T.recentTransactions),
                  if (recent.isEmpty)
                    const _EmptyCard()
                  else
                    ...recent.map((tx) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: kWhite,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: kBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${fmtDate(tx.date)} · ${tx.type == 'borrower' ? T.sale : T.purchase}',
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: kInkSoft,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    '${tx.type == 'borrower' ? '+' : '−'}${fmtCurrency(tx.totalAmount)}',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                        color: tx.type == 'borrower'
                                            ? kRed
                                            : kGreen),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tx.products
                                    .map((p) =>
                                        '${p.name} ${p.qty}${p.unit}')
                                    .join(', '),
                                style: const TextStyle(
                                    fontSize: 12, color: kInkSoft),
                              ),
                            ],
                          ),
                        )),
                  const SizedBox(height: 20),

                  // ── Bottom Buttons ────────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/products'),
                          icon: const Text('🧀'),
                          label: Text(T.products),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: kBorder),
                            foregroundColor: kInk,
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/reports'),
                          icon: const Text('📊'),
                          label: Text(T.reports),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: kBorder),
                            foregroundColor: kInk,
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _HeroStat extends StatelessWidget {
  final String label, value;
  const _HeroStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: const TextStyle(
                    fontFamily: 'Syne',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: kAmberLight)),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 11, color: Colors.white.withValues(alpha: 0.55))),
          ],
        ),
      );
}

class _BigButton extends StatelessWidget {
  final String icon, title, subtitle;
  final Color color;
  final VoidCallback onTap;
  const _BigButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(icon, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 8),
              Text(title,
                  style: const TextStyle(
                      fontFamily: 'Syne',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: kWhite)),
              Text(subtitle,
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.7))),
            ],
          ),
        ),
      );
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorder),
        ),
        child: const Text('No recent transactions',
            style: TextStyle(color: kInkSoft)),
      );
}
