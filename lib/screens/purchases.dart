import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class PurchasesScreen extends StatefulWidget {
  const PurchasesScreen({super.key});

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
  final _search = TextEditingController();
  String _filter = 'Todos';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final filters = ['Todos', 'Solicitud', 'Aprobado', 'Rechazado', 'Recibido'];
    final list = state.purchases.where((p) {
      final matchesSearch = p.number.toLowerCase().contains(_search.text.toLowerCase()) ||
          p.supplierName.toLowerCase().contains(_search.text.toLowerCase()) ||
          p.documentNumber.toLowerCase().contains(_search.text.toLowerCase());
      final matchesFilter = _filter == 'Todos' || p.status == _filter;
      return matchesSearch && matchesFilter;
    }).toList();
    return AppPage(
      title: 'Registro de compras',
      userName: user.name,
      trailing: IconButton(
        tooltip: 'Nueva compra',
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewPurchaseScreen())),
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
      ),
      bottomBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
        child: PrimaryButton(
          text: 'Nueva compra',
          icon: Icons.add,
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewPurchaseScreen())),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Buscar proveedor, registro o documento…',
                prefixIcon: Icon(Icons.search, size: 20),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, i) {
                final f = filters[i];
                final selected = _filter == f;
                return GestureDetector(
                  onTap: () => setState(() => _filter = f),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                    ),
                    child: Text(
                      f,
                      style: TextStyle(fontSize: 11.5, color: selected ? Colors.white : AppColors.textSecondary),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? EmptyState(
                    message: 'Aún no hay compras${_filter == 'Todos' ? '' : ' en estado $_filter'}.',
                    actionText: 'Nueva compra',
                    onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewPurchaseScreen())),
                    icon: Icons.shopping_cart_outlined,
                  )
                : RefreshIndicator(
                    onRefresh: () => context.read<AppState>().refreshAll(),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: list.map((p) => _purchaseCard(context, p)).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _purchaseCard(BuildContext context, Compra p) {
    final user = context.read<AppState>().currentUser!;
    final goReceive = user.isWarehouse && p.status == 'Aprobado';
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      showAccent: true,
      accent: p.status == 'Rechazado' ? AppColors.error : AppColors.compras,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => goReceive ? ReceivePurchaseScreen(purchaseId: p.id) : PurchaseDetailScreen(purchaseId: p.id),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(p.number, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary)),
              const Spacer(),
              StatusChip(p.status, small: true),
            ],
          ),
          const SizedBox(height: 6),
          Text(p.supplierName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 2),
          Text(
            '${p.documentLabel} · ${shortDate(p.createdAt)} · ${p.itemCount} producto(s)',
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(money(p.total), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const Spacer(),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ],
      ),
    );
  }
}

class _PurchaseLine {
  final Product product;
  int qty;
  final TextEditingController priceController;

  _PurchaseLine(this.product, {double? price})
      : qty = 1,
        priceController = TextEditingController(text: (price ?? product.price).toStringAsFixed(2));

  double get price => double.tryParse(priceController.text.replaceAll(',', '.')) ?? 0;
  double get total => qty * price;
  void dispose() => priceController.dispose();
}

class NewPurchaseScreen extends StatefulWidget {
  final int? initialProductId;
  const NewPurchaseScreen({super.key, this.initialProductId});

  @override
  State<NewPurchaseScreen> createState() => _NewPurchaseScreenState();
}

class _NewPurchaseScreenState extends State<NewPurchaseScreen> {
  int _step = 0;
  int? _supplierId;
  String _documentType = 'Factura';
  final _documentNumber = TextEditingController();
  final _owner = TextEditingController(text: 'GAALDADI S.A.C.');
  final _managedBy = TextEditingController();
  DateTime _date = DateTime.now();
  final _search = TextEditingController();
  final List<_PurchaseLine> _lines = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _managedBy.text = state.currentUser?.name ?? '';
    if (widget.initialProductId != null) {
      final p = state.productById(widget.initialProductId!);
      if (p != null) _lines.add(_PurchaseLine(p));
    }
  }

  @override
  void dispose() {
    _documentNumber.dispose();
    _owner.dispose();
    _managedBy.dispose();
    _search.dispose();
    for (final l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  double get _subtotal => _lines.fold(0, (a, b) => a + b.total);
  double get _igv => double.parse((_subtotal * 0.18).toStringAsFixed(2));
  double get _total => double.parse((_subtotal + _igv).toStringAsFixed(2));

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    return AppPage(
      title: 'Nueva compra',
      userName: user.name,
      onBack: () {
        if (_step > 0) {
          setState(() => _step--);
        } else {
          Navigator.pop(context);
        }
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: StepIndicator(current: _step, labels: const ['Datos', 'Productos', 'Revisar']),
          ),
          Expanded(
            child: IndexedStack(
              index: _step,
              children: [
                _dataStep(state),
                _productsStep(state),
                _reviewStep(state),
              ],
            ),
          ),
          _bottomBar(state),
        ],
      ),
    );
  }

  Widget _dataStep(AppState state) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Datos de la compra', style: AppText.section),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('N.° de registro'),
                  InputDecorator(
                    decoration: const InputDecoration(fillColor: AppColors.background),
                    child: Text(
                      'Automático',
                      style: TextStyle(fontSize: 14, color: AppColors.textSecondary.withValues(alpha: 0.9)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: AppDateField(label: 'Fecha de emisión', value: _date, required: true, onChanged: (d) => setState(() => _date = d))),
          ],
        ),
        const SizedBox(height: 12),
        AppDropdown<int>(
          label: 'Proveedor',
          value: _supplierId,
          required: true,
          hint: 'Selecciona un proveedor',
          items: state.suppliers.map((s) => DropdownMenuItem<int>(
                value: s['id'] as int,
                child: Text('${s['name']}', overflow: TextOverflow.ellipsis),
              )).toList(),
          onChanged: (v) => setState(() => _supplierId = v),
        ),
        const SizedBox(height: 12),
        AppDropdown<String>(
          label: 'Comprobante',
          value: _documentType,
          required: true,
          items: const [
            DropdownMenuItem(value: 'Factura', child: Text('Factura')),
            DropdownMenuItem(value: 'Boleta de Venta', child: Text('Boleta de Venta')),
            DropdownMenuItem(value: 'Recibo por Honorario', child: Text('Recibo por Honorario')),
            DropdownMenuItem(value: 'No tiene', child: Text('No tiene')),
            DropdownMenuItem(value: 'Ticket', child: Text('Ticket')),
            DropdownMenuItem(value: 'Nota de Despacho/sin IGV', child: Text('Nota de Despacho/sin IGV')),
            DropdownMenuItem(value: 'Nota de Despacho/con IGV', child: Text('Nota de Despacho/con IGV')),
          ],
          onChanged: (v) => setState(() => _documentType = v ?? 'Factura'),
        ),
        const SizedBox(height: 12),
        AppTextField(label: 'N.° comprobante', controller: _documentNumber, hint: 'Ej. F001-000245'),
        const SizedBox(height: 12),
        AppTextField(label: 'Propietario', controller: _owner, required: true, hint: 'Empresa propietaria'),
        const SizedBox(height: 12),
        AppTextField(label: 'Gestionado por', controller: _managedBy, required: true, hint: 'Responsable de la compra'),
        const SizedBox(height: 12),
        AppDropdown<String>(
          label: 'Moneda',
          value: 'Soles',
          items: const [
            DropdownMenuItem(value: 'Soles', child: Text('Soles')),
            DropdownMenuItem(value: 'Dólares', child: Text('Dólares')),
          ],
          onChanged: (_) {},
        ),
        const SizedBox(height: 8),
        const Text(
          'La fecha, hora y número de registro se generan automáticamente.',
          style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _productsStep(AppState state) {
    final list = state.products.where((p) {
      final q = _search.text.toLowerCase();
      return p.name.toLowerCase().contains(q) || p.code.toLowerCase().contains(q);
    }).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Buscar o escanear producto…',
              prefixIcon: Icon(Icons.search, size: 20),
              suffixIcon: Icon(Icons.qr_code_scanner, size: 20),
            ),
          ),
        ),
        if (_lines.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Productos agregados', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  ..._lines.map((l) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(l.product.name, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500)),
                                  Text('${l.product.unit} · ${money(l.price)}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            QuantityStepper(
                              value: l.qty,
                              min: 1,
                              onChanged: (v) => setState(() => l.qty = v),
                            ),
                            SizedBox(
                              width: 72,
                              child: TextField(
                                controller: l.priceController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.right,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                            IconButton(
                              onPressed: () => setState(() {
                                _lines.remove(l);
                                l.dispose();
                              }),
                              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                            ),
                          ],
                        ),
                      )),
                  const Divider(height: 14),
                  Row(
                    children: [
                      Text('${_lines.length} producto(s)', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      const Spacer(),
                      Text(money(_subtotal), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: list.isEmpty
              ? const EmptyState(message: 'No se encontraron productos.', icon: Icons.search_off)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final p = list[i];
                    final added = _lines.any((l) => l.product.id == p.id);
                    return AppCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                Text('${p.code} · ${money(p.price)} · Stock ${p.stock.toStringAsFixed(0)}', style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          added
                              ? const Icon(Icons.check_circle, color: AppColors.success, size: 20)
                              : IconButton(
                                  onPressed: () => setState(() => _lines.add(_PurchaseLine(p))),
                                  icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                                ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        if (_lines.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.white,
            child: Row(
              children: [
                const Text('Subtotal', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                const Spacer(),
                Text(money(_subtotal), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(width: 12),
                const Text('IGV 18%', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                const SizedBox(width: 4),
                Text(money(_igv), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _reviewStep(AppState state) {
    final supplier = state.suppliers.where((s) => s['id'] == _supplierId).firstOrNull;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Revisar compra', style: AppText.section),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              InfoRow('Proveedor', supplier?['name'] as String? ?? '—'),
              InfoRow('Comprobante', '$_documentType ${_documentNumber.text}'.trim()),
              InfoRow('Fecha de emisión', DateFormat('dd/MM/yyyy').format(_date)),
              InfoRow('Propietario', _owner.text),
              InfoRow('Gestionado por', _managedBy.text),
              InfoRow('Moneda', 'Soles'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Productos', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ..._lines.map((l) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.product.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                              Text('${l.qty} ${l.product.unit} x ${money(l.price)}', style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        Text(money(l.total), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  )),
              const Divider(height: 18),
              InfoRow('Subtotal', money(_subtotal)),
              InfoRow('IGV (18%)', money(_igv)),
              const Divider(height: 18),
              Row(
                children: [
                  const Text('Total', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text(money(_total), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.primary)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const AppCard(
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: AppColors.primary),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Al enviar a aprobación, el gerente recibirá la compra y podrá aprobarla o rechazarla con motivo.',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Puedes guardar como borrador y completar la información después.',
          style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _bottomBar(AppState state) {
    if (_step == 2) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
        child: Column(
          children: [
            PrimaryButton(
              text: 'Enviar a aprobación',
              icon: Icons.send,
              loading: _saving,
              onPressed: () => _save(state, 'Solicitud'),
            ),
            const SizedBox(height: 8),
            SecondaryButton(
              text: 'Guardar borrador',
              icon: Icons.save_outlined,
              onPressed: _saving ? null : () => _save(state, 'Borrador'),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
      child: Row(
        children: [
          Expanded(
            child: SecondaryButton(
              text: 'Atrás',
              icon: Icons.arrow_back,
              onPressed: () => setState(() => _step--),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: PrimaryButton(
              text: 'Siguiente',
              icon: Icons.arrow_forward,
              onPressed: () {
                if (_step == 0) {
                  if (_supplierId == null || _owner.text.trim().isEmpty || _managedBy.text.trim().isEmpty) {
                    showToast(context, 'Completa proveedor, propietario y gestionado por', error: true);
                    return;
                  }
                  setState(() => _step = 1);
                } else {
                  if (_lines.isEmpty) {
                    showToast(context, 'Agrega al menos un producto', error: true);
                    return;
                  }
                  setState(() => _step = 2);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save(AppState state, String status) async {
    final supplier = state.suppliers.where((s) => s['id'] == _supplierId).firstOrNull;
    final ok = await showConfirmDialog(
      context,
      title: status == 'Borrador' ? '¿Guardar borrador?' : '¿Registrar la compra?',
      message: '${supplier?['name'] ?? ''} · ${money(_total)}\n${_lines.length} producto(s)',
      confirmText: status == 'Borrador' ? 'Guardar' : 'Confirmar',
    );
    if (!ok) return;
    setState(() => _saving = true);
    try {
      final number = await state.createPurchase(
        supplierId: _supplierId!,
        documentType: _documentType,
        documentNumber: _documentNumber.text,
        owner: _owner.text,
        managedBy: _managedBy.text,
        status: status,
        items: _lines.map((l) => {'productId': l.product.id, 'qty': l.qty, 'price': l.price}).toList(),
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => PurchaseSuccessScreen(number: number, isDraft: status == 'Borrador')),
      );
    } catch (e) {
      if (!mounted) return;
      showToast(context, e.toString(), error: true);
      setState(() => _saving = false);
    }
  }
}

class PurchaseSuccessScreen extends StatelessWidget {
  final String number;
  final bool isDraft;
  const PurchaseSuccessScreen({super.key, required this.number, this.isDraft = false});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return AppPage(
      title: isDraft ? 'Borrador guardado' : 'Compra registrada',
      userName: state.currentUser!.name,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(color: Color(0xFFE6F4EC), shape: BoxShape.circle),
                child: const Icon(Icons.check_circle, color: AppColors.success, size: 64),
              ),
              const SizedBox(height: 18),
              Text(isDraft ? 'Borrador guardado' : '¡Compra registrada!', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(number, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primary)),
              const SizedBox(height: 6),
              Text(
                isDraft
                    ? 'Puedes completar los datos y enviarla a aprobación cuando esté lista.'
                    : 'La compra fue enviada a aprobación del gerente.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                text: 'Ver compra',
                icon: Icons.visibility_outlined,
                onPressed: () {
                  Compra? found;
                  for (final p in state.purchases) {
                    if (p.number == number) {
                      found = p;
                      break;
                    }
                  }
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => PurchaseDetailScreen(purchaseId: found?.id ?? 0)),
                  );
                },
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                text: 'Volver a la lista',
                icon: Icons.list_alt,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PurchaseDetailScreen extends StatefulWidget {
  final int purchaseId;
  const PurchaseDetailScreen({super.key, required this.purchaseId});

  @override
  State<PurchaseDetailScreen> createState() => _PurchaseDetailScreenState();
}

class _PurchaseDetailScreenState extends State<PurchaseDetailScreen> {
  late Future<List<PurchaseItem>> _itemsFuture;

  @override
  void initState() {
    super.initState();
    _itemsFuture = context.read<AppState>().loadPurchaseItems(widget.purchaseId);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final p = state.purchaseById(widget.purchaseId);
    if (p == null) {
      return AppPage(title: 'Detalle de compra', userName: user.name, child: const EmptyState(message: 'Compra no encontrada.'));
    }
    return AppPage(
      title: 'Detalle de compra',
      userName: user.name,
      child: FutureBuilder<List<PurchaseItem>>(
        future: _itemsFuture,
        builder: (context, snapshot) {
          final items = snapshot.data ?? const <PurchaseItem>[];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                showAccent: true,
                accent: p.status == 'Rechazado' ? AppColors.error : AppColors.compras,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(p.number, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primary)),
                        const Spacer(),
                        StatusChip(p.status),
                      ],
                    ),
                    const SizedBox(height: 10),
                    InfoRow('Proveedor', p.supplierName),
                    InfoRow('Comprobante', p.documentLabel),
                    InfoRow('Fecha', shortDateTime(p.createdAt)),
                    InfoRow('Propietario', p.owner),
                    InfoRow('Gestionado por', p.managedBy),
                    if (p.rejectionReason.isNotEmpty) InfoRow('Motivo de rechazo', p.rejectionReason, valueColor: AppColors.error),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Productos', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
                    else
                      ...items.map((i) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(i.productName, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
                                      Text(
                                        '${i.quantity.toStringAsFixed(0)} ${i.unit} x ${money(i.price)}${i.receivedQty > 0 ? ' · Recibido: ${i.receivedQty.toStringAsFixed(0)}' : ''}',
                                        style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(money(i.total), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          )),
                    const Divider(height: 18),
                    InfoRow('Subtotal', money(p.subtotal)),
                    InfoRow('IGV (18%)', money(p.igv)),
                    const Divider(height: 18),
                    Row(
                      children: [
                        const Text('Total', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        const Spacer(),
                        Text(money(p.total), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.primary)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Historial', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    _historyRow('Creada', shortDateTime(p.createdAt), AppColors.primary),
                    if (p.approvedAt != null) _historyRow('Aprobada', shortDateTime(p.approvedAt), AppColors.success),
                    if (p.receivedAt != null) _historyRow('Recibida', shortDateTime(p.receivedAt), AppColors.almacen),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (user.isManager && p.status == 'Solicitud') ...[
                PrimaryButton(
                  text: 'Aprobar compra',
                  icon: Icons.check,
                  color: AppColors.success,
                  onPressed: () async {
                    final ok = await showConfirmDialog(
                      context,
                      title: '¿Aprobar compra?',
                      message: '${p.number} · ${p.supplierName} · ${money(p.total)}',
                      confirmText: 'Aprobar',
                    );
                    if (ok) {
                      await context.read<AppState>().approvePurchase(p.id);
                      if (context.mounted) showToast(context, 'Compra aprobada');
                    }
                  },
                ),
                const SizedBox(height: 10),
                SecondaryButton(
                  text: 'Rechazar',
                  icon: Icons.close,
                  color: AppColors.error,
                  onPressed: () => _reject(context, p),
                ),
              ],
              if (user.isWarehouse && p.status == 'Aprobado') ...[
                PrimaryButton(
                  text: 'Recibir compra',
                  icon: Icons.move_to_inbox_outlined,
                  color: AppColors.almacen,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ReceivePurchaseScreen(purchaseId: p.id)),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _historyRow(String title, String date, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 12))),
          Text(date, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Future<void> _reject(BuildContext context, Compra p) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rechazar compra'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Motivo obligatorio'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim().isNotEmpty),
            child: const Text('Rechazar', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<AppState>().approvePurchase(p.id, reject: true, reason: controller.text.trim());
      if (context.mounted) showToast(context, 'Compra rechazada');
    }
  }
}

class ReceivePurchaseScreen extends StatefulWidget {
  final int purchaseId;
  const ReceivePurchaseScreen({super.key, required this.purchaseId});

  @override
  State<ReceivePurchaseScreen> createState() => _ReceivePurchaseScreenState();
}

class _ReceivePurchaseScreenState extends State<ReceivePurchaseScreen> {
  List<PurchaseItem>? _items;
  final Map<int, TextEditingController> _controllers = {};
  bool _loading = true;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final state = context.read<AppState>();
    final items = await state.loadPurchaseItems(widget.purchaseId);
    for (final item in items) {
      _controllers[item.id] = TextEditingController(text: item.quantity.toStringAsFixed(0));
    }
    if (mounted) {
      setState(() {
        _items = items;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final p = state.purchaseById(widget.purchaseId);
    if (p == null) {
      return AppPage(title: 'Recepción de compra', userName: user.name, child: const EmptyState(message: 'Compra no encontrada.'));
    }
    return AppPage(
      title: 'Recepción de compra',
      userName: user.name,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AppCard(
                  showAccent: true,
                  accent: AppColors.almacen,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(p.number, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.primary)),
                          const Spacer(),
                          StatusChip(p.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      InfoRow('Proveedor', p.supplierName),
                      InfoRow('Comprobante', p.documentLabel),
                      InfoRow('Total', money(p.total)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const SectionTitle('Cantidades recibidas'),
                const SizedBox(height: 8),
                ...(_items ?? []).map((item) {
                  return AppCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.productName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 2),
                        Text('Pedido: ${item.quantity.toStringAsFixed(0)} ${item.unit} · Precio: ${money(item.price)}', style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text('Recibido', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 80,
                              child: TextField(
                                controller: _controllers[item.id],
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(vertical: 9)),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(item.unit, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            const Spacer(),
                            if ((double.tryParse(_controllers[item.id]?.text ?? '') ?? 0) != item.quantity)
                              const Text('Diferencia', style: TextStyle(fontSize: 10.5, color: AppColors.warning, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 10),
                const AppCard(
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 18, color: AppColors.warning),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Si la cantidad recibida es menor, la diferencia queda marcada y el stock se actualiza solo con lo recibido.',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  text: 'Confirmar recepción',
                  icon: Icons.check,
                  color: AppColors.almacen,
                  loading: _working,
                  onPressed: _receive,
                ),
              ],
            ),
    );
  }

  Future<void> _receive() async {
    final state = context.read<AppState>();
    final items = _items ?? [];
    final received = <Map<String, dynamic>>[];
    for (final item in items) {
      final qty = double.tryParse(_controllers[item.id]?.text ?? '0') ?? 0;
      if (qty < 0 || qty > item.quantity) {
        showToast(context, 'La cantidad recibida no puede superar la pedida.', error: true);
        return;
      }
      received.add({'itemId': item.id, 'productId': item.productId, 'qty': qty});
    }
    final ok = await showConfirmDialog(
      context,
      title: '¿Confirmar recepción?',
      message: 'Se actualizará el stock con las cantidades recibidas.',
      confirmText: 'Confirmar',
    );
    if (!ok) return;
    setState(() => _working = true);
    try {
      await state.receivePurchase(widget.purchaseId, received);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Recepción registrada'),
          content: const Text('El stock fue actualizado y la compra quedó como Recibido.'),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Entendido'))],
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      showToast(context, e.toString().replaceFirst('Exception: ', ''), error: true);
      setState(() => _working = false);
    }
  }
}
