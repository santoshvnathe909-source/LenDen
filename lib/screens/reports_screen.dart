import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/strings.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(builder: (context, state, _) {
      final T = kStrings[state.language]!;
      final totalSales = state.transactions
          .where((t) => t.type == 'borrower')
          .fold(0.0, (s, t) => s + t.totalAmount);
      final totalPurchases = state.transactions
          .where((t) => t.type == 'provider')
          .fold(0.0, (s, t) => s + t.totalAmount);
      final totalPayments =
          state.payments.fold(0.0, (s, p) => s + p.amount);
      final totalOutstanding =
          state.borrowers.fold(0.0, (s, b) => s + b.balance);
      final profit = totalSales - totalPurchases;

      return Scaffold(
        appBar: AppBar(
          title: Text(T.reportsAnalytics),
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              onPressed: () => Navigator.pop(context)),
          actions: [
            LangSwitcher(
                current: state.language, onChanged: state.setLanguage),
            const SizedBox(width: 12),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Summary Grid ──────────────────────────────────────────────
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.0,
              children: [
                StatCard(
                    value: fmtCurrency(totalSales),
                    label: T.totalSales,
                    valueColor: kAmberDark,
                    bg: const Color(0xFFFFF3DC)),
                StatCard(
                    value: fmtCurrency(totalPurchases),
                    label: T.totalPurchases,
                    valueColor: kGreen,
                    bg: kGreenLight),
                StatCard(
                    value: fmtCurrency(totalPayments),
                    label: T.paymentsReceived,
                    valueColor: kInk,
                    bg: kWhite),
                StatCard(
                    value: fmtCurrency(totalOutstanding),
                    label: T.outstanding,
                    valueColor: kRed,
                    bg: kRedLight),
              ],
            ),
            const SizedBox(height: 16),

            // ── P&L ───────────────────────────────────────────────────────
            SectionCard(title: T.plSummary, rows: [
              ReportRow(
                  label: T.totalRevenue,
                  value: fmtCurrency(totalSales),
                  valueColor: kGreen),
              ReportRow(
                  label: T.totalPurchases,
                  value: fmtCurrency(totalPurchases),
                  valueColor: kRed),
              ReportRow(
                  label: T.grossProfit,
                  value:
                      '${profit >= 0 ? '+' : ''}${fmtCurrency(profit)}',
                  valueColor: profit >= 0 ? kGreen : kRed),
            ]),

            // ── Inventory ─────────────────────────────────────────────────
            SectionCard(
              title: T.inventoryStatus,
              rows: state.products
                  .map((p) => ReportRow(
                        label: '${emojiFor(p.name)} ${p.name}',
                        value: '${p.stock} ${p.unit}',
                        valueColor:
                            p.stock < 20 ? kRed : kGreen,
                      ))
                  .toList(),
            ),

            // ── Top Borrowers ─────────────────────────────────────────────
            SectionCard(
              title: T.topBorrowers,
              rows: ([...state.borrowers]
                    ..sort((a, b) => b.balance.compareTo(a.balance)))
                  .take(5)
                  .map((b) => ReportRow(
                        label: b.name,
                        value: fmtCurrency(b.balance),
                        valueColor:
                            b.balance > 0 ? kRed : kGreen,
                      ))
                  .toList(),
            ),

            // ── Payment Methods ───────────────────────────────────────────
            SectionCard(
              title: T.paymentMethods,
              rows: ['Cash', 'UPI', 'Bank Transfer'].map((m) {
                final total = state.payments
                    .where((p) => p.method == m)
                    .fold(0.0, (s, p) => s + p.amount);
                return ReportRow(
                    label: m, value: fmtCurrency(total));
              }).toList(),
            ),

            const SizedBox(height: 40),
          ],
        ),
      );
    });
  }
}
