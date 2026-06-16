import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import '../models/app_state.dart';
import '../models/app_models.dart';
import '../models/strings.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';

class NewTransactionScreen extends StatefulWidget {
  final dynamic person; // Borrower or DairyProvider
  final String type; // 'borrower' or 'provider'
  const NewTransactionScreen(
      {super.key, required this.person, required this.type});

  @override
  State<NewTransactionScreen> createState() => _NewTransactionScreenState();
}

class _NewTransactionScreenState extends State<NewTransactionScreen> {
  final Map<String, double> _qtys = {};
  final Map<String, double> _prices = {};
  String _date = todayIso();
  bool _saved = false;
  double _savedTotal = 0;
  List<TxProduct> _savedItems = [];

  String _normalizePhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 10) return '91$digits';
    if (digits.length == 11 && digits.startsWith('0'))
      return '91${digits.substring(1)}';
    return digits;
  }

  Future<void> _launchWhatsApp(
      BuildContext context, String phone, String text) async {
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.read<AppState>();
    for (final p in state.products) {
      _prices[p.id] ??= p.price;
    }
  }

  List<TxProduct> get _lineItems {
    final state = context.read<AppState>();
    return state.products.where((p) => (_qtys[p.id] ?? 0) > 0).map((p) {
      final qty = _qtys[p.id]!;
      final price = _prices[p.id] ?? p.price;
      return TxProduct(
          id: p.id,
          name: p.name,
          unit: p.unit,
          qty: qty,
          price: price,
          total: qty * price);
    }).toList();
  }

  double get _grandTotal => _lineItems.fold(0.0, (s, p) => s + p.total);

  Future<void> _save(AppState state, AppStrings T) async {
    if (_grandTotal == 0) {
      showAppToast(context, T.addAtLeastOne);
      return;
    }
    final items = _lineItems;
    final tx = Transaction(
      id: generateId(),
      type: widget.type,
      personId: widget.person.id,
      products: items,
      totalAmount: _grandTotal,
      date: _date,
    );
    await state.addTransaction(tx);
    setState(() {
      _saved = true;
      _savedTotal = _grandTotal;
      _savedItems = items;
    });
    showAppToast(context, T.transactionSaved);
  }

  String _buildWaText(AppStrings T, AppState state) {
    final lines = _savedItems
        .map((p) =>
            '${emojiFor(p.name)} ${p.name} — ${p.qty} ${p.unit} × ${fmtCurrency(p.price)} = ${fmtCurrency(p.total)}')
        .join('\n');
    String balanceLine = '';
    if (widget.type == 'borrower') {
      final live = state.borrowers.firstWhere((b) => b.id == widget.person.id,
          orElse: () => widget.person);
      balanceLine = '\n${T.outstanding}: ${fmtCurrency(live.balance)}';
    }
    return '🥛 *${T.appName}*\n${fmtDate(_date)}\n\n$lines\n\n*${T.grandTotal}: ${fmtCurrency(_savedTotal)}*$balanceLine';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(builder: (context, state, _) {
      final T = kStrings[state.language]!;

      if (_saved) {
        final waText = _buildWaText(T, state);
        return Scaffold(
          appBar: AppBar(
            title: Text(T.transactionSaved),
            leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context)),
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: kGreenLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: kGreen),
                  ),
                  child: Column(children: [
                    const Text('✅', style: TextStyle(fontSize: 40)),
                    const SizedBox(height: 8),
                    Text(fmtCurrency(_savedTotal),
                        style: const TextStyle(
                            fontFamily: 'Syne',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: kGreen)),
                    const SizedBox(height: 4),
                    Text('${_savedItems.length} products · ${fmtDate(_date)}',
                        style: const TextStyle(fontSize: 13, color: kInkSoft)),
                  ]),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  const Text('💬 ', style: TextStyle(fontSize: 20)),
                  const Text('WhatsApp Preview',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                ]),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2F5CB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFC2E59E)),
                  ),
                  child: Text(waText,
                      style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          color: Color(0xFF1a3a1a))),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                      child: ElevatedButton(
                          onPressed: () async {
                            await _launchWhatsApp(
                                context, widget.person.phone, waText);
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF25D366),
                              foregroundColor: kWhite),
                          child: Text(T.sendOnWhatsapp))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: kBorder),
                              foregroundColor: kInk,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12))),
                          child: Text(T.done))),
                ]),
              ],
            ),
          ),
        );
      }

      return Scaffold(
        appBar: AppBar(
          title: Text(
              '${widget.type == 'borrower' ? T.newSale : T.purchase} — ${widget.person.name}'),
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              onPressed: () => Navigator.pop(context)),
          actions: [
            LangSwitcher(current: state.language, onChanged: state.setLanguage),
            const SizedBox(width: 12),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            // Date
            Text(T.date,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: kInkSoft)),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.parse(_date),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null)
                  setState(
                      () => _date = picked.toIso8601String().substring(0, 10));
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: kWhite,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: kBorder, width: 1.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(fmtDate(_date),
                        style: const TextStyle(fontSize: 15, color: kInk)),
                    const Icon(Icons.calendar_today, size: 18, color: kInkSoft),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Products
            ...state.products.map((p) {
              final qty = _qtys[p.id] ?? 0;
              final price = _prices[p.id] ?? p.price;
              final rowTotal = qty * price;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${emojiFor(p.name)} ${p.name}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 15)),
                            Text('Stock: ${p.stock} ${p.unit}',
                                style: const TextStyle(
                                    fontSize: 12, color: kInkSoft)),
                          ],
                        ),
                        Row(children: [
                          SizedBox(
                            width: 70,
                            child: TextFormField(
                              initialValue: price.toString(),
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 8),
                                  isDense: true),
                              onChanged: (v) => setState(() =>
                                  _prices[p.id] = double.tryParse(v) ?? price),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text('₹/${p.unit}',
                              style: const TextStyle(
                                  fontSize: 11, color: kInkSoft)),
                        ]),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(children: [
                      _QtyBtn(
                        label: '−',
                        onTap: () => setState(
                            () => _qtys[p.id] = (qty - 0.5).clamp(0, 9999)),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 70,
                        child: TextFormField(
                          key: ValueKey(p.id),
                          initialValue: qty > 0 ? qty.toString() : '',
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                              hintText: '0',
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 8),
                              isDense: true),
                          onChanged: (v) => setState(
                              () => _qtys[p.id] = double.tryParse(v) ?? 0),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _QtyBtn(
                        label: '+',
                        onTap: () => setState(() => _qtys[p.id] = qty + 0.5),
                      ),
                      const SizedBox(width: 10),
                      Text(p.unit,
                          style:
                              const TextStyle(fontSize: 13, color: kInkSoft)),
                      const Spacer(),
                      if (rowTotal > 0)
                        Text(fmtCurrency(rowTotal),
                            style: const TextStyle(
                                fontFamily: 'Syne',
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: kAmberDark)),
                    ]),
                  ],
                ),
              );
            }),

            // Grand Total
            if (_grandTotal > 0)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(
                  color: kInk,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(T.grandTotal,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                    Text(fmtCurrency(_grandTotal),
                        style: const TextStyle(
                            fontFamily: 'Syne',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: kAmberLight)),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            PrimaryButton(
                label: T.saveTransaction,
                onPressed: () async {
                  await _save(state, T);
                }),
          ],
        ),
      );
    });
  }
}

class _QtyBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QtyBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: kCream,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kBorder, width: 1.5),
          ),
          child: Text(label,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        ),
      );
}
