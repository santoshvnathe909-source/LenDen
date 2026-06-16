import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/app_models.dart';
import '../models/strings.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String? _editingId;
  bool _showForm = false;
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  String _unit = 'Liter';

  void _startAdd() {
    _editingId = null;
    _nameCtrl.clear();
    _priceCtrl.clear();
    _stockCtrl.clear();
    _unit = 'Liter';
    setState(() => _showForm = true);
  }

  void _startEdit(Product p) {
    _editingId = p.id;
    _nameCtrl.text = p.name;
    _priceCtrl.text = p.price.toString();
    _stockCtrl.text = p.stock.toString();
    _unit = p.unit;
    setState(() => _showForm = true);
  }

  void _saveForm(AppState state, AppStrings T) {
    if (_nameCtrl.text.isEmpty || _priceCtrl.text.isEmpty) {
      showAppToast(context, T.fillAllFields);
      return;
    }
    final p = Product(
      id: _editingId ?? 'p${generateId()}',
      name: _nameCtrl.text.trim(),
      unit: _unit,
      price: double.tryParse(_priceCtrl.text) ?? 0,
      stock: double.tryParse(_stockCtrl.text) ?? 0,
    );
    if (_editingId != null) {
      state.updateProduct(p);
      showAppToast(context, T.productUpdated);
    } else {
      state.addProduct(p);
      showAppToast(context, T.productAdded);
    }
    setState(() {
      _showForm = false;
      _editingId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(builder: (context, state, _) {
      final T = kStrings[state.language]!;
      return Scaffold(
        appBar: AppBar(
          title: Text(T.productsAndPricing),
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              onPressed: () => Navigator.pop(context)),
          actions: [
            LangSwitcher(
                current: state.language, onChanged: state.setLanguage),
            const SizedBox(width: 12),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _startAdd,
          child: const Icon(Icons.add),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            // ── Form ───────────────────────────────────────────────────────
            if (_showForm) ...[
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                    color: kWhite,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: kBorder)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_editingId != null ? T.editProduct : T.addProduct,
                        style: const TextStyle(
                            fontFamily: 'Syne',
                            fontSize: 16,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 14),
                    TextField(
                        controller: _nameCtrl,
                        decoration:
                            InputDecoration(labelText: T.productName)),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _unit,
                          decoration: InputDecoration(labelText: T.unit),
                          items: ['Liter', 'Kg', 'Piece']
                              .map((u) => DropdownMenuItem(
                                  value: u, child: Text(u)))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _unit = v ?? 'Liter'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                            controller: _priceCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                InputDecoration(labelText: T.price)),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    TextField(
                        controller: _stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            InputDecoration(labelText: T.currentStock)),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(
                          child: PrimaryButton(
                              label: T.save,
                              onPressed: () => _saveForm(state, T))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: OutlinedButton(
                              onPressed: () =>
                                  setState(() => _showForm = false),
                              style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: kBorder),
                                  foregroundColor: kInk,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(12))),
                              child: Text(T.cancel))),
                    ]),
                  ],
                ),
              ),
            ],

            // ── Product Cards ──────────────────────────────────────────────
            ...state.products.map((p) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: kWhite,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: kBorder)),
                  child: Row(children: [
                    Text(emojiFor(p.name),
                        style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15)),
                            const SizedBox(height: 2),
                            Text('${p.unit} · Stock: ${p.stock}',
                                style: const TextStyle(
                                    fontSize: 12, color: kInkSoft)),
                            const SizedBox(height: 2),
                            Text(
                              p.stock < 20 ? T.lowStock : T.inStock,
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: p.stock < 20 ? kRed : kGreen),
                            ),
                          ]),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                              color: kWarm,
                              borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            '${fmtCurrency(p.price)}/${p.unit}',
                            style: const TextStyle(
                                fontFamily: 'Syne',
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: kAmberDark),
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => _startEdit(p),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                                border: Border.all(color: kBorder),
                                borderRadius: BorderRadius.circular(9)),
                            child: Text(T.edit,
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ]),
                )),
          ],
        ),
      );
    });
  }
}
