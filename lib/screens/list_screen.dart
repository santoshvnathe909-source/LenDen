import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/app_models.dart';
import '../models/strings.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';
import '../services/share_service.dart';

class ListScreen extends StatefulWidget {
  final String tabType; // 'borrowers' or 'providers'
  const ListScreen({super.key, required this.tabType});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  late String _tab;
  final _searchCtrl = TextEditingController();
  String _search = '';

  @override
  void initState() {
    super.initState();
    _tab = widget.tabType;
    _searchCtrl.addListener(() => setState(() => _search = _searchCtrl.text));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showAddBorrower(AppState state, AppStrings T) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kCream,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 24, 20, MediaQuery.of(context).viewInsets.bottom + 40),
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
            Text(T.addBorrower,
                style: const TextStyle(
                    fontFamily: 'Syne',
                    fontSize: 20,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: T.name)),
            const SizedBox(height: 12),
            TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: T.mobile)),
            const SizedBox(height: 12),
            TextField(
                controller: addrCtrl,
                decoration: InputDecoration(labelText: T.address)),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                  child: PrimaryButton(
                      label: T.addBorrower,
                      onPressed: () async {
                        if (nameCtrl.text.isEmpty || phoneCtrl.text.isEmpty)
                          return;
                        await state.addBorrower(Borrower(
                          id: state.nextBorrowerId,
                          name: nameCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          address: addrCtrl.text.trim(),
                          dateAdded: todayIso(),
                          status: 'Active',
                          balance: 0,
                        ));
                        Navigator.pop(context);
                        showAppToast(context, T.productAdded);
                      })),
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
                      child: Text(T.cancel))),
            ]),
          ],
        ),
      ),
    );
  }

  void _showAddProvider(AppState state, AppStrings T) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kCream,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 24, 20, MediaQuery.of(context).viewInsets.bottom + 40),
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
            Text(T.addProvider,
                style: const TextStyle(
                    fontFamily: 'Syne',
                    fontSize: 20,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: T.name)),
            const SizedBox(height: 12),
            TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: T.mobile)),
            const SizedBox(height: 12),
            TextField(
                controller: addrCtrl,
                decoration: InputDecoration(labelText: T.address)),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                  child: PrimaryButton(
                      label: T.addProvider,
                      color: kGreen,
                      textColor: kWhite,
                      onPressed: () async {
                        if (nameCtrl.text.isEmpty || phoneCtrl.text.isEmpty)
                          return;
                        await state.addProvider(DairyProvider(
                          id: state.nextProviderId,
                          name: nameCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          address: addrCtrl.text.trim(),
                          dateAdded: todayIso(),
                        ));
                        Navigator.pop(context);
                        showAppToast(context, T.productAdded);
                      })),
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
                      child: Text(T.cancel))),
            ]),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(builder: (context, state, _) {
      final T = kStrings[state.language]!;
      final filteredBorrowers = state.borrowers
          .where((b) =>
              b.name.toLowerCase().contains(_search.toLowerCase()) ||
              b.phone.contains(_search))
          .toList()
        ..sort((a, b) => a.id.compareTo(b.id));
      final filteredProviders = state.providers
          .where((p) =>
              p.name.toLowerCase().contains(_search.toLowerCase()) ||
              p.phone.contains(_search))
          .toList();

      return Scaffold(
        appBar: AppBar(
          title: Text(_tab == 'borrowers' ? T.borrowerList : T.providers),
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              onPressed: () => Navigator.pop(context)),
          actions: [
            LangSwitcher(
                current: state.language, onChanged: state.setLanguage),
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed: () {
                if (_tab == 'borrowers') {
                  ShareService.shareBorrowers(context, state);
                } else if (_tab == 'providers') {
                  ShareService.shareProviders(context, state);
                } else {
                  ShareService.shareProducts(context, state);
                }
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _tab == 'borrowers'
              ? _showAddBorrower(state, T)
              : _showAddProvider(state, T),
          child: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            // ── Tabs ────────────────────────────────────────────────────────
            Container(
              margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: kWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kBorder),
              ),
              child: Row(children: [
                for (final tab in [
                  ('borrowers', T.borrowers),
                  ('providers', T.providers)
                ])
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _tab = tab.$1;
                        _searchCtrl.clear();
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: _tab == tab.$1 ? kInk : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          tab.$2,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _tab == tab.$1 ? kWhite : kInkSoft,
                          ),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),

            // ── Search ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: _tab == 'borrowers'
                      ? T.searchBorrowers
                      : T.searchProviders,
                  prefixIcon: const Icon(Icons.search, color: kInkSoft),
                ),
              ),
            ),

            // ── List ────────────────────────────────────────────────────────
            Expanded(
              child: _tab == 'borrowers'
                  ? filteredBorrowers.isEmpty
                      ? _EmptyState(T.noBorrowers)
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                          itemCount: filteredBorrowers.length,
                          itemBuilder: (_, i) => _BorrowerCard(
                              borrower: filteredBorrowers[i],
                              T: T,
                              onTap: () => Navigator.pushNamed(
                                  context, '/borrower-detail',
                                  arguments: filteredBorrowers[i])),
                        )
                  : filteredProviders.isEmpty
                      ? _EmptyState(T.noProviders)
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                          itemCount: filteredProviders.length,
                          itemBuilder: (_, i) => _ProviderCard(
                              provider: filteredProviders[i],
                              onTap: () => Navigator.pushNamed(
                                  context, '/provider-detail',
                                  arguments: filteredProviders[i])),
                        ),
            ),
          ],
        ),
      );
    });
  }
}

// ── Borrower Card (Large ID) ──────────────────────────────────────────────────
class _BorrowerCard extends StatelessWidget {
  final Borrower borrower;
  final AppStrings T;
  final VoidCallback onTap;
  const _BorrowerCard(
      {required this.borrower, required this.T, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kBorder),
            boxShadow: [
              BoxShadow(
                  color: kInk.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2))
            ],
          ),
          child: Row(
            children: [
              // ── ID Block ────────────────────────────────────────────────
              Container(
                width: 72,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: const BoxDecoration(
                  color: kInk,
                  borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(16)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      T.id,
                      style: const TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.5,
                        color: kAmberLight,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${borrower.id}',
                      style: const TextStyle(
                        fontFamily: 'Syne',
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: kWhite,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Info ────────────────────────────────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        borrower.name,
                        style: const TextStyle(
                          fontFamily: 'Syne',
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: kInk,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text('📞 ${borrower.phone}',
                          style: const TextStyle(
                              fontSize: 12, color: kInkSoft)),
                      const SizedBox(height: 6),
                      StatusChip(
                          label: borrower.status,
                          isActive: borrower.status == 'Active'),
                    ],
                  ),
                ),
              ),

              // ── Balance ──────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      fmtCurrency(borrower.balance),
                      style: TextStyle(
                        fontFamily: 'Syne',
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color:
                            borrower.balance == 0 ? kGreen : kRed,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(T.outstanding,
                        style: const TextStyle(
                            fontSize: 10, color: kInkSoft)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

// ── Provider Card ─────────────────────────────────────────────────────────────
class _ProviderCard extends StatelessWidget {
  final DairyProvider provider;
  final VoidCallback onTap;
  const _ProviderCard({required this.provider, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: kGreenLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  provider.name[0],
                  style: const TextStyle(
                      fontFamily: 'Syne',
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: kGreen),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(provider.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15),
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('📞 ${provider.phone}',
                        style: const TextStyle(
                            fontSize: 12, color: kInkSoft)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: kInkSoft),
            ],
          ),
        ),
      );
}

class _EmptyState extends StatelessWidget {
  final String text;
  const _EmptyState(this.text);
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📭', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(text, style: const TextStyle(color: kInkSoft, fontSize: 15)),
          ],
        ),
      );
}
