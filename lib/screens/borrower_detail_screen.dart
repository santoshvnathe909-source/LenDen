import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import '../models/app_state.dart';
import '../models/app_models.dart';
import '../models/strings.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';

class BorrowerDetailScreen extends StatelessWidget {
  final Borrower borrower;
  const BorrowerDetailScreen({super.key, required this.borrower});

  String _normalizePhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 10) return '91$digits';
    if (digits.length == 11 && digits.startsWith('0'))
      return '91${digits.substring(1)}';
    return digits;
  }

  Future<void> _launchWhatsApp(
      String phone, String text, BuildContext context) async {
    final normalized = _normalizePhone(phone);
    if (normalized.isEmpty) {
      showAppToast(context, 'Invalid phone number');
      return;
    }

    final appUrl = Uri(
      scheme: 'whatsapp',
      host: 'send',
      queryParameters: {'phone': normalized, 'text': text},
    );
    final waMeUrl = Uri(
      scheme: 'https',
      host: 'wa.me',
      pathSegments: [normalized],
      queryParameters: {'text': text},
    );
    final webUrl = Uri(
      scheme: 'https',
      host: 'api.whatsapp.com',
      path: 'send',
      queryParameters: {'phone': normalized, 'text': text},
    );

    final candidates = [appUrl, waMeUrl, webUrl];
    for (final url in candidates) {
      try {
        final launched = await launchUrl(url,
            mode: LaunchMode.externalApplication);
        if (launched) {
          return;
        }
      } catch (e) {
        debugPrint('WhatsApp launch failed for $url: $e');
      }
    }

    await _showWhatsAppDiagnostics(
        context, normalized, appUrl.toString(), waMeUrl.toString());
  }

  Future<void> _showWhatsAppDiagnostics(BuildContext context,
      String normalizedPhone, String appUrl, String webUrl) async {
    await showDialog(
        context: context,
        builder: (ctx) {
          return AlertDialog(
            title: const Text('WhatsApp launch failed'),
            content: SingleChildScrollView(
              child: ListBody(children: [
                Text('Normalized: $normalizedPhone'),
                const SizedBox(height: 8),
                const Text('App URL:'),
                SelectableText(appUrl),
                const SizedBox(height: 8),
                const Text('Web URL:'),
                SelectableText(webUrl),
              ]),
            ),
            actions: [
              TextButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: appUrl));
                    Navigator.of(ctx).pop();
                    showAppToast(context, 'App URL copied to clipboard');
                  },
                  child: const Text('Copy App URL')),
              TextButton(
                  onPressed: () async {
                    try {
                      await launchUrl(Uri.parse(webUrl),
                          mode: LaunchMode.externalApplication);
                    } catch (_) {}
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Open Web URL')),
              TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Close')),
            ],
          );
        });
  }

  void _openWhatsApp(Borrower b, AppStrings T, BuildContext context) async {
    final msg =
        '🥛 ${T.appName}\n${fmtDate(todayIso())}\n\n${T.outstanding}: ${fmtCurrency(b.balance)}\n\n${T.name}: ${b.name}';
    await _launchWhatsApp(b.phone, msg, context);
  }

  void _showPaymentSheet(BuildContext context, AppState state, AppStrings T) {
    final amtCtrl = TextEditingController();
    String method = 'Cash';
    String date = todayIso();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kCream,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
              20, 24, 20, MediaQuery.of(ctx).viewInsets.bottom + 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                  child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color: kBorder,
                          borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Text('${T.recordPaymentTitle} — ${borrower.name}',
                  style: const TextStyle(
                      fontFamily: 'Syne',
                      fontSize: 18,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: kWarm,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                    '${T.outstanding}: ${fmtCurrency(borrower.balance)}',
                    style: const TextStyle(fontSize: 14)),
              ),
              const SizedBox(height: 16),
              TextField(
                  controller: amtCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: T.amountPaid)),
              const SizedBox(height: 12),
              Text(T.paymentMethod,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: kInkSoft)),
              const SizedBox(height: 8),
              Row(children: [
                for (final m in [
                  ('Cash', '💵'),
                  ('UPI', '📱'),
                  ('Bank Transfer', '🏦')
                ])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () => setS(() => method = m.$1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: method == m.$1
                                ? const Color(0xFFFFF3DC)
                                : kWhite,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: method == m.$1 ? kAmber : kBorder,
                                width: 1.5),
                          ),
                          child: Column(children: [
                            Text(m.$2, style: const TextStyle(fontSize: 20)),
                            const SizedBox(height: 4),
                            Text(m.$1,
                                style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: kInkSoft)),
                          ]),
                        ),
                      ),
                    ),
                  ),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(
                    child: PrimaryButton(
                        label: T.savePayment,
                        color: kGreen,
                        textColor: kWhite,
                        onPressed: () async {
                          final amt = double.tryParse(amtCtrl.text);
                          if (amt == null || amt <= 0) return;
                          await state.addPayment(Payment(
                            id: generateId(),
                            borrowerId: borrower.id,
                            amount: amt,
                            method: method,
                            date: date,
                          ));
                          Navigator.pop(ctx);
                          showAppToast(context, T.paymentRecorded);
                          // After saving, if balance is cleared, offer to delete borrower
                          final updated = state.borrowers.firstWhere(
                              (b) => b.id == borrower.id,
                              orElse: () => borrower);
                          if (updated.balance <= 0) {
                            final shouldDelete = await showDialog<bool>(
                              context: context,
                              builder: (dialogCtx) => AlertDialog(
                                title: Text(T.confirmDelete),
                                content: Text(
                                    'Borrower has zero balance. ${T.confirmDelete}'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogCtx, false),
                                    child: Text(T.cancel),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogCtx, true),
                                    child: Text(T.delete),
                                  ),
                                ],
                              ),
                            );
                            if (shouldDelete == true) {
                              await state.deleteBorrower(borrower.id);
                              Navigator.pop(context);
                            }
                          }
                        })),
                const SizedBox(width: 10),
                Expanded(
                    child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: kBorder),
                            foregroundColor: kInk,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                        child: Text(T.cancel))),
              ]),
            ],
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(builder: (context, state, _) {
      final T = kStrings[state.language]!;
      // live borrower (balance may update)
      final liveBorrower = state.borrowers
          .firstWhere((b) => b.id == borrower.id, orElse: () => borrower);
      final txs = state.transactions
          .where((t) => t.type == 'borrower' && t.personId == borrower.id)
          .toList();
      final pays =
          state.payments.where((p) => p.borrowerId == borrower.id).toList();

      // merge and sort
      final entries = [
        ...txs.map((t) => _Entry(date: t.date, isTx: true, tx: t, pay: null)),
        ...pays.map((p) => _Entry(date: p.date, isTx: false, tx: null, pay: p)),
      ]..sort((a, b) => b.date.compareTo(a.date));

      return Scaffold(
        appBar: AppBar(
          title: Text(liveBorrower.name),
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              onPressed: () => Navigator.pop(context)),
          actions: [
            LangSwitcher(current: state.language, onChanged: state.setLanguage),
            const SizedBox(width: 12),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Balance Card ─────────────────────────────────────────────
            BalanceCard(
              label: T.outstandingBalance,
              value: fmtCurrency(liveBorrower.balance),
              trailing: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${T.id} #${liveBorrower.id}',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 12)),
                  const SizedBox(height: 4),
                  Text('📞 ${liveBorrower.phone}',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 13)),
                  const SizedBox(height: 6),
                  StatusChip(
                      label: liveBorrower.status,
                      isActive: liveBorrower.status == 'Active'),
                ],
              ),
            ),

            // ── Action Buttons ───────────────────────────────────────────
            Row(children: [
              Expanded(
                  child: ElevatedButton(
                      onPressed: () => Navigator.pushNamed(
                              context, '/new-transaction', arguments: {
                            'person': liveBorrower,
                            'type': 'borrower'
                          }),
                      child: Text(T.newEntry))),
              const SizedBox(width: 8),
              Expanded(
                  child: ElevatedButton(
                      onPressed: () => _showPaymentSheet(context, state, T),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: kGreen, foregroundColor: kWhite),
                      child: Text(T.recordPayment))),
              const SizedBox(width: 8),
              ElevatedButton(
                  onPressed: () => _openWhatsApp(liveBorrower, T, context),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: kWhite),
                  child: const Text('💬')),
            ]),
            const SizedBox(height: 20),

            // ── History ──────────────────────────────────────────────────
            SectionTitle(T.transactionHistory),
            if (entries.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: kWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kBorder)),
                child: Text(T.noTransactions,
                    style: const TextStyle(color: kInkSoft)),
              )
            else
              ...entries.map((e) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: kWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kBorder)),
                    child: e.isTx
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(fmtDate(e.date),
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: kInkSoft,
                                          fontWeight: FontWeight.w600)),
                                  Row(
                                    children: [
                                      Text('+${fmtCurrency(e.tx!.totalAmount)}',
                                          style: const TextStyle(
                                              fontFamily: 'Syne',
                                              fontWeight: FontWeight.w800,
                                              fontSize: 15,
                                              color: kRed)),
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: () async {
                                          final shouldDelete =
                                              await showDialog<bool>(
                                            context: context,
                                            builder: (dialogCtx) => AlertDialog(
                                              title: Text(T.confirmDelete),
                                              content: Text(
                                                  'Delete this transaction entry?'),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          dialogCtx, false),
                                                  child: Text(T.cancel),
                                                ),
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          dialogCtx, true),
                                                  child: Text(T.delete),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (shouldDelete == true) {
                                            await state
                                                .deleteTransaction(e.tx!.id);
                                            showAppToast(
                                                context, 'Transaction deleted');
                                          }
                                        },
                                        child: const Icon(Icons.delete_outline,
                                            size: 20, color: kRed),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              ...e.tx!.products.map((p) => Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                        '${emojiFor(p.name)} ${p.name} — ${p.qty} ${p.unit} × ${fmtCurrency(p.price)} = ${fmtCurrency(p.total)}',
                                        style: const TextStyle(
                                            fontSize: 13, color: kInkSoft)),
                                  )),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${fmtDate(e.date)} · ${T.payment}',
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: kInkSoft,
                                            fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 4),
                                    Text('💳 ${e.pay!.method}',
                                        style: const TextStyle(
                                            fontSize: 13, color: kInkSoft)),
                                  ]),
                              Text('−${fmtCurrency(e.pay!.amount)}',
                                  style: const TextStyle(
                                      fontFamily: 'Syne',
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      color: kGreen)),
                            ],
                          ),
                  )),
            const SizedBox(height: 60),
          ],
        ),
      );
    });
  }
}

class _Entry {
  final String date;
  final bool isTx;
  final Transaction? tx;
  final Payment? pay;
  _Entry(
      {required this.date,
      required this.isTx,
      required this.tx,
      required this.pay});
}
