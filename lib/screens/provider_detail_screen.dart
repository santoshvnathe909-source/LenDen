import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/app_state.dart';
import '../models/app_models.dart';
import '../models/strings.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';

class ProviderDetailScreen extends StatelessWidget {
  final DairyProvider provider;
  const ProviderDetailScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(builder: (context, state, _) {
      final T = kStrings[state.language]!;
      final txs = state.transactions
          .where((t) => t.type == 'provider' && t.personId == provider.id)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      final totalPurchased = txs.fold(0.0, (s, t) => s + t.totalAmount);

      return Scaffold(
        appBar: AppBar(
          title: Text(provider.name),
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
            BalanceCard(
              label: T.totalPurchased,
              value: fmtCurrency(totalPurchased),
              trailing: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('📞 ${provider.phone}',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(provider.address,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 12)),
                ],
              ),
            ),
            Row(children: [
              Expanded(
                  child: ElevatedButton(
                      onPressed: () => Navigator.pushNamed(
                          context, '/new-transaction',
                          arguments: {
                            'person': provider,
                            'type': 'provider'
                          }),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: kGreen,
                          foregroundColor: kWhite),
                      child: Text(T.recordPurchase))),
              const SizedBox(width: 8),
              ElevatedButton(
                  onPressed: () async {
                    final msg = Uri.encodeComponent(
                        '🥛 Dear ${provider.name}, total purchased: ${fmtCurrency(totalPurchased)}');
                    final url = Uri.parse(
                        'https://wa.me/${provider.phone}?text=$msg');
                    if (await canLaunchUrl(url)) launchUrl(url);
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: kWhite),
                  child: const Text('💬')),
            ]),
            const SizedBox(height: 20),
            SectionTitle(T.purchaseHistory),
            if (txs.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: kWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kBorder)),
                child: Text(T.noPurchases,
                    style: const TextStyle(color: kInkSoft)),
              )
            else
              ...txs.map((tx) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: kWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kBorder)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(fmtDate(tx.date),
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: kInkSoft,
                                      fontWeight: FontWeight.w600)),
                              Text(fmtCurrency(tx.totalAmount),
                                  style: const TextStyle(
                                      fontFamily: 'Syne',
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      color: kGreen)),
                            ]),
                        ...tx.products.map((p) => Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                  '${emojiFor(p.name)} ${p.name} — ${p.qty} ${p.unit} × ${fmtCurrency(p.price)} = ${fmtCurrency(p.total)}',
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: kInkSoft)),
                            )),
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
