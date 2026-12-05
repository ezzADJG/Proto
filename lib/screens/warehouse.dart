import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'purchases.dart';

class WarehouseScreen extends StatelessWidget {
  const WarehouseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final pending = state.requests.where((r) => ['Autorizado', 'En preparación', 'Listo'].contains(r.status)).toList();
    final urgent = pending.where((r) => r.urgent).length;
    final incoming = state.purchases.where((p) => p.status == 'Aprobado').toList();
    return AppPage(
      title: 'Almacén',
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: KpiCard(label: 'Por atender', value: '${pending.length}', icon: Icons.pending_actions, color: AppColors.almacen)),
              const SizedBox(width: 10),
              Expanded(child: KpiCard(label: 'Urgentes', value: '$urgent', icon: Icons.priority_high, color: AppColors.error)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: KpiCard(label: 'Stock bajo', value: '${state.lowStock.length}', icon: Icons.inventory_2_outlined, color: AppColors.warning)),
              const SizedBox(width: 10),
              Expanded(child: KpiCard(label: 'Entradas por registrar', value: '${incoming.length}', icon: Icons.local_shipping_outlined, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 18),
          ModuleTile(
            title: 'Inventario',
            subtitle: 'Stock por categoría y semáforo',
            icon: Icons.inventory_2_outlined,
            color: AppColors.almacen,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen())),
          ),
          ModuleTile(
            title: 'Recepción de compras',
            subtitle: 'Compras aprobadas pendientes de recibir',
            icon: Icons.move_to_inbox_outlined,
            color: AppColors.compras,
            count: incoming.length,
            onTap: () => _showIncoming(context, incoming),
          ),
          const SizedBox(height: 8),
          SectionTitle('Requerimientos por atender', action: Text('${pending.length}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
          const SizedBox(height: 10),
          if (pending.isEmpty)
            const EmptyState(message: 'No hay requerimientos pendientes de entrega.', icon: Icons.task_alt)
          else
            ...pending.map((r) => AppCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  showAccent: true,
                  accent: r.urgent ? AppColors.error : AppColors.almacen,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AttendRequestScreen(requestId: r.id)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(color: AppColors.almacen.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(9)),
                        child: const Icon(Icons.inventory_2_outlined, color: AppColors.almacen, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(r.number, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
                                if (r.urgent) ...[
                                  const SizedBox(width: 6),
                                  const Text('Urgente', style: TextStyle(fontSize: 10, color: AppColors.error, fontWeight: FontWeight.w600)),
                                ],
                              ],
                            ),
                            Text('${r.requesterName} · ${r.area}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      StatusChip(r.status, small: true),
                      const SizedBox(width: 2),
                      const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  void _showIncoming(BuildContext context, List<Compra> incoming) {
    if (incoming.isEmpty) {
      showToast(context, 'No hay compras aprobadas pendientes de recepción.');
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SectionTitle('Compras por recibir'),
              const SizedBox(height: 10),
              ...incoming.map((p) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.shopping_cart_outlined, color: AppColors.compras),
                    title: Text(p.number, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: Text('${p.supplierName} · ${money(p.total)}', style: const TextStyle(fontSize: 11)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ReceivePurchaseScreen(purchaseId: p.id)));
                    },
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key, this.initialLowOnly = false});

  final bool initialLowOnly;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _search = TextEditingController();
  String _category = 'Todas';
  late bool _lowOnly = widget.initialLowOnly;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final categories = ['Todas', ...state.products.map((p) => p.category).toSet()];
    final list = state.products.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(_search.text.toLowerCase()) || p.code.toLowerCase().contains(_search.text.toLowerCase());
      final matchesCategory = _category == 'Todas' || p.category == _category;
      final matchesLow = !_lowOnly || p.lowStock;
      return matchesSearch && matchesCategory && matchesLow;
    }).toList();
    return AppPage(
      title: 'Inventario',
      userName: user.name,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Buscar producto o escanear…',
                prefixIcon: Icon(Icons.search, size: 20),
                suffixIcon: Icon(Icons.qr_code_scanner, size: 20),
              ),
            ),
          ),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, i) {
                final c = categories[i];
                final selected = _category == c;
                return GestureDetector(
                  onTap: () => setState(() => _category = c),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.almacen : AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: selected ? AppColors.almacen : AppColors.border),
                    ),
                    child: Text(c, style: TextStyle(fontSize: 11, color: selected ? Colors.white : AppColors.textSecondary)),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('Solo stock bajo', style: TextStyle(fontSize: 12)),
                Switch(
                  value: _lowOnly,
                  onChanged: (v) => setState(() => _lowOnly = v),
                  activeTrackColor: AppColors.warning,
                ),
                const Spacer(),
                Text('${list.length} productos', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(message: 'No se encontraron productos.', icon: Icons.search_off)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final p = list[i];
                      final color = p.lowStock ? AppColors.error : (p.mediumStock ? AppColors.warning : AppColors.success);
                      return AppCard(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p.id))),
                        child: Row(
                          children: [
                            Container(width: 9, height: 9, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                  Text('${p.code} · ${p.category} · ${p.location}', style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('${p.stock.toStringAsFixed(0)} ${p.unit}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
                                Text('mín. ${p.minStock.toStringAsFixed(0)}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                              ],
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 18),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class ProductDetailScreen extends StatelessWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final p = state.productById(productId);
    if (p == null) {
      return AppPage(title: 'Producto', userName: user.name, child: const EmptyState(message: 'Producto no encontrado.'));
    }
    final color = p.lowStock ? AppColors.error : (p.mediumStock ? AppColors.warning : AppColors.success);
    return AppPage(
      title: 'Ficha de producto',
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            showAccent: true,
            accent: color,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                      child: Icon(Icons.inventory_2_outlined, color: color, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          Text('${p.code} · ${p.category}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: KpiCard(label: 'Stock actual', value: '${p.stock.toStringAsFixed(0)} ${p.unit}', icon: Icons.warehouse_outlined, color: color)),
                    const SizedBox(width: 10),
                    Expanded(child: KpiCard(label: 'Mínimo / máximo', value: '${p.minStock.toStringAsFixed(0)} / ${p.maxStock.toStringAsFixed(0)}', icon: Icons.rule, color: AppColors.textSecondary)),
                  ],
                ),
                const SizedBox(height: 10),
                InfoRow('Ubicación', p.location),
                InfoRow('Precio referencial', money(p.price)),
                InfoRow('Estado', p.lowStock ? 'Stock bajo' : (p.mediumStock ? 'Stock medio' : 'Stock OK'), valueColor: color, bold: true),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const SectionTitle('Últimos movimientos'),
          const SizedBox(height: 8),
          FutureBuilder<List<Movement>>(
            future: state.loadMovements(productId),
            builder: (context, snapshot) {
              final list = snapshot.data ?? const <Movement>[];
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
              }
              if (list.isEmpty) return const EmptyState(message: 'Sin movimientos registrados.', icon: Icons.swap_vert);
              return Column(
                children: list.take(8).map((m) => AppCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      child: Row(
                        children: [
                          Icon(m.type == 'Entrada' ? Icons.arrow_downward : Icons.arrow_upward, size: 18, color: m.type == 'Entrada' ? AppColors.success : AppColors.error),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${m.type} · ${m.quantity.toStringAsFixed(0)} ${p.unit}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                                Text('${m.document} · ${m.reason}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          Text(shortDate(m.createdAt), style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        ],
                      ),
                    )).toList(),
              );
            },
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            text: 'Solicitar compra',
            icon: Icons.add_shopping_cart,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewPurchaseScreen(initialProductId: p.id))),
          ),
        ],
      ),
    );
  }
}

class AttendRequestScreen extends StatefulWidget {
  final int requestId;
  const AttendRequestScreen({super.key, required this.requestId});

  @override
  State<AttendRequestScreen> createState() => _AttendRequestScreenState();
}

class _AttendRequestScreenState extends State<AttendRequestScreen> {
  List<RequestItem>? _items;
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
    final items = await state.loadRequestItems(widget.requestId);
    for (final item in items) {
      final stock = state.productById(item.productId)?.stock ?? 0;
      final suggested = item.approvedQty > stock ? stock : item.approvedQty;
      _controllers[item.id] = TextEditingController(text: suggested.toStringAsFixed(0));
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
    final req = state.requestById(widget.requestId);
    if (req == null) {
      return AppPage(title: 'Atender requerimiento', userName: user.name, child: const EmptyState(message: 'Requerimiento no encontrado.'));
    }
    return AppPage(
      title: 'Atender requerimiento',
      userName: user.name,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AppCard(
                  showAccent: true,
                  accent: req.urgent ? AppColors.error : AppColors.almacen,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(req.number, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.primary)),
                          const Spacer(),
                          StatusChip(req.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      InfoRow('Solicitante', req.requesterName),
                      InfoRow('Área', req.area),
                      InfoRow('Prioridad', req.priority, valueColor: req.urgent ? AppColors.error : AppColors.text),
                      if (req.reason.isNotEmpty) InfoRow('Motivo', req.reason),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const SectionTitle('Productos a entregar'),
                const SizedBox(height: 8),
                ...(_items ?? []).map((item) {
                  final product = state.productById(item.productId);
                  final stock = product?.stock ?? 0;
                  return AppCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.productName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                  Text(
                                    'Aprobado: ${item.approvedQty.toStringAsFixed(0)} ${item.unit} · Stock: ${stock.toStringAsFixed(0)}',
                                    style: TextStyle(fontSize: 10.5, color: stock < item.approvedQty ? AppColors.warning : AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 80,
                              child: TextField(
                                controller: _controllers[item.id],
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(vertical: 10)),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(item.unit, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                        if (stock < item.approvedQty)
                          const Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: Text(
                              'Stock insuficiente: se entregará lo disponible.',
                              style: TextStyle(fontSize: 10.5, color: AppColors.warning),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        text: 'En preparación',
                        onPressed: _working
                            ? null
                            : () async {
                                await context.read<AppState>().updateRequestStatus(req.id, 'En preparación');
                                if (context.mounted) showToast(context, 'Requerimiento en preparación');
                              },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SecondaryButton(
                        text: 'Listo',
                        color: AppColors.primary,
                        onPressed: _working
                            ? null
                            : () async {
                                await context.read<AppState>().updateRequestStatus(req.id, 'Listo');
                                if (context.mounted) showToast(context, 'Requerimiento listo para entrega');
                              },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                PrimaryButton(
                  text: 'Entregar y actualizar stock',
                  icon: Icons.check,
                  color: AppColors.almacen,
                  loading: _working,
                  onPressed: _deliver,
                ),
              ],
            ),
    );
  }

  Future<void> _deliver() async {
    final state = context.read<AppState>();
    final items = _items ?? [];
    final delivered = <Map<String, dynamic>>[];
    for (final item in items) {
      final text = _controllers[item.id]?.text ?? '0';
      final qty = double.tryParse(text.replaceAll(',', '.')) ?? 0;
      if (qty > item.approvedQty) {
        showToast(context, 'La cantidad entregada no puede superar la aprobada.', error: true);
        return;
      }
      delivered.add({
        'itemId': item.id,
        'productId': item.productId,
        'requestedQty': item.requestedQty,
        'approvedQty': item.approvedQty,
        'qty': qty,
      });
    }
    final ok = await showConfirmDialog(
      context,
      title: '¿Entregar requerimiento?',
      message: 'Se descontará el stock de los productos entregados. Esta acción no se puede deshacer.',
      confirmText: 'Entregar',
    );
    if (!ok) return;
    setState(() => _working = true);
    try {
      final result = await state.deliverRequest(widget.requestId, delivered);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(result['complete'] == true ? 'Entrega completa' : 'Entrega parcial'),
          content: Text(
            result['complete'] == true
                ? 'Stock actualizado. El requerimiento quedó como Entregado.'
                : 'Se entregó lo disponible. El requerimiento quedó en preparación y el solicitante fue notificado.',
          ),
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
