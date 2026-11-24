import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'warehouse.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  String _filter = 'Todos';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final all = state.requests;
    final filtered = _filter == 'Todos' ? all : all.where((r) => r.status == _filter).toList();
    final filters = ['Todos', 'Solicitado', 'Autorizado', 'En preparación', 'Listo', 'Entregado', 'Rechazado'];
    return AppPage(
      title: 'Requerimiento',
      userName: user.name,
      trailing: IconButton(
        tooltip: 'Nuevo requerimiento',
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewRequestScreen())),
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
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
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                        color: selected ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    message: 'Aún no hay requerimientos${_filter == 'Todos' ? '' : ' en estado $_filter'}.',
                    actionText: 'Nuevo requerimiento',
                    onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewRequestScreen())),
                    icon: Icons.assignment_outlined,
                  )
                : RefreshIndicator(
                    onRefresh: () => context.read<AppState>().refreshAll(),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (user.isManager || user.isWarehouse)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              '${filtered.length} requerimiento(s)',
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ),
                        ...filtered.map((r) => _requestCard(context, r)),
                        const SizedBox(height: 70),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _requestCard(BuildContext context, Requerimiento r) {
    final state = context.read<AppState>();
    final user = state.currentUser!;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      showAccent: true,
      accent: r.urgent ? AppColors.error : AppColors.requerimiento,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => user.isWarehouse && ['Autorizado', 'En preparación', 'Listo'].contains(r.status)
              ? AttendRequestScreen(requestId: r.id)
              : RequestDetailScreen(requestId: r.id),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(r.number, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary)),
              const SizedBox(width: 8),
              if (r.urgent)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                  child: const Text('Urgente', style: TextStyle(fontSize: 10, color: AppColors.error, fontWeight: FontWeight.w600)),
                ),
              const Spacer(),
              StatusChip(r.status, small: true),
            ],
          ),
          const SizedBox(height: 8),
          Text(r.requesterName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 2),
          Text(
            '${r.area} · ${r.itemCount} producto(s) · ${shortDate(r.createdAt)}',
            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
          ),
          if (r.reason.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(r.reason, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }
}

class NewRequestScreen extends StatefulWidget {
  const NewRequestScreen({super.key});

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<NewRequestScreen> {
  int _step = 0;
  String? _category;
  final Map<int, int> _selected = {};
  final _search = TextEditingController();
  String _area = 'Planta';
  String _priority = 'Normal';
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  final _reason = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _search.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    return AppPage(
      title: 'Nuevo requerimiento',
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
            child: StepIndicator(current: _step, labels: const ['Categoría', 'Productos', 'Datos']),
          ),
          Expanded(
            child: IndexedStack(
              index: _step,
              children: [
                _categoryStep(),
                _productsStep(state),
                _dataStep(state),
              ],
            ),
          ),
          if (_step > 0) _bottomBar(state),
        ],
      ),
    );
  }

  Widget _categoryStep() {
    final categories = [
      ('EPP', Icons.health_and_safety_outlined, AppColors.requerimiento, 'Equipos de protección'),
      ('Insumos', Icons.science_outlined, AppColors.almacen, 'Insumos de planta'),
      ('Repuestos', Icons.settings_outlined, AppColors.activo, 'Repuestos y accesorios'),
      ('Combustibles', Icons.local_gas_station_outlined, AppColors.finanzas, 'Combustibles y aceites'),
      ('Útiles', Icons.edit_outlined, AppColors.ventas, 'Útiles de oficina'),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('¿Qué necesitas pedir?', style: AppText.section),
        const SizedBox(height: 4),
        const Text('Elige una categoría para ver los productos disponibles.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.25,
          children: categories.map((c) {
            final selected = _category == c.$1;
            return GestureDetector(
              onTap: () => setState(() {
                _category = c.$1;
                _step = 1;
              }),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primarySoft : AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: selected ? AppColors.primary : AppColors.border.withValues(alpha: 0.6)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: c.$3.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                      child: Icon(c.$2, color: c.$3, size: 24),
                    ),
                    const SizedBox(height: 10),
                    Text(c.$1, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    Text(c.$4, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _productsStep(AppState state) {
    final list = state.products
        .where((p) => p.category == _category && (p.name.toLowerCase().contains(_search.text.toLowerCase()) || p.code.toLowerCase().contains(_search.text.toLowerCase())))
        .toList();
    return Column(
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
        Expanded(
          child: list.isEmpty
              ? const EmptyState(message: 'No hay productos en esta categoría.', icon: Icons.search_off)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final p = list[i];
                    final qty = _selected[p.id] ?? 0;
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
                                Text(
                                  '${p.code} · Stock ${p.stock.toStringAsFixed(0)} ${p.unit}${p.lowStock ? ' · Stock bajo' : ''}',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: p.lowStock ? AppColors.warning : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          QuantityStepper(
                            value: qty,
                            max: p.stock.toInt(),
                            onChanged: (v) => setState(() {
                              if (v == 0) {
                                _selected.remove(p.id);
                              } else {
                                _selected[p.id] = v;
                              }
                            }),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        if (_selected.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.white,
            child: Row(
              children: [
                const Icon(Icons.shopping_basket_outlined, size: 18, color: AppColors.primary),
                const SizedBox(width: 6),
                Text('${_selected.length} producto(s) · ${_selected.values.fold<int>(0, (a, b) => a + b)} unidades', style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _dataStep(AppState state) {
    final selectedProducts = _selected.entries.map((e) => state.productById(e.key)).whereType<Product>().toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Datos del requerimiento', style: AppText.section),
        const SizedBox(height: 12),
        AppDropdown<String>(
          label: 'Área destino',
          value: _area,
          required: true,
          items: const [
            DropdownMenuItem(value: 'Planta', child: Text('Planta')),
            DropdownMenuItem(value: 'Mantenimiento', child: Text('Mantenimiento')),
            DropdownMenuItem(value: 'Almacén', child: Text('Almacén')),
            DropdownMenuItem(value: 'Transporte', child: Text('Transporte')),
            DropdownMenuItem(value: 'Administración', child: Text('Administración')),
          ],
          onChanged: (v) => setState(() => _area = v ?? 'Planta'),
        ),
        const SizedBox(height: 12),
        const FieldLabel('Prioridad', required: true),
        Row(
          children: [
            Expanded(
              child: _priorityButton('Normal', 'Para el flujo normal', AppColors.primary),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _priorityButton('Urgente', 'Detiene la operación', AppColors.error),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AppDateField(label: 'Fecha requerida', value: _date, required: true, onChanged: (d) => setState(() => _date = d)),
        const SizedBox(height: 12),
        AppTextField(
          label: 'Motivo (opcional)',
          controller: _reason,
          hint: 'Explica brevemente para qué lo necesitas',
          maxLines: 3,
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Resumen', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...selectedProducts.map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      children: [
                        Expanded(child: Text(p.name, style: const TextStyle(fontSize: 12))),
                        Text('${_selected[p.id]} ${p.unit}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  )),
              const Divider(height: 16),
              Text('${_selected.length} producto(s) · ${_selected.values.fold<int>(0, (a, b) => a + b)} unidades', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _priorityButton(String value, String subtitle, Color color) {
    final selected = _priority == value;
    return GestureDetector(
      onTap: () => setState(() => _priority = value),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.08) : AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? color : AppColors.border, width: selected ? 1.5 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? color : AppColors.text)),
            Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _bottomBar(AppState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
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
              text: _step == 2 ? 'Enviar requerimiento' : 'Siguiente',
              icon: _step == 2 ? Icons.send : Icons.arrow_forward,
              loading: _sending,
              onPressed: () {
                if (_step == 1) {
                  if (_selected.isEmpty) {
                    showToast(context, 'Agrega al menos un producto', error: true);
                    return;
                  }
                  setState(() => _step = 2);
                } else {
                  _send(state);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _send(AppState state) async {
    final total = _selected.values.fold<int>(0, (a, b) => a + b);
    final ok = await showConfirmDialog(
      context,
      title: '¿Enviar requerimiento?',
      message: '${_selected.length} producto(s) · $total unidades\nÁrea: $_area · Prioridad: $_priority',
      confirmText: 'Confirmar envío',
    );
    if (!ok) return;
    setState(() => _sending = true);
    try {
      final number = await state.createRequest(
        area: _area,
        priority: _priority,
        reason: _reason.text,
        items: _selected.entries.map((e) => {'productId': e.key, 'qty': e.value}).toList(),
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => RequestSuccessScreen(number: number)),
      );
    } catch (e) {
      if (!mounted) return;
      showToast(context, e.toString(), error: true);
      setState(() => _sending = false);
    }
  }
}

class RequestSuccessScreen extends StatelessWidget {
  final String number;
  const RequestSuccessScreen({super.key, required this.number});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return AppPage(
      title: 'Requerimiento enviado',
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
              const Text('¡Requerimiento enviado!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(number, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primary)),
              const SizedBox(height: 6),
              const Text(
                'Tu jefe recibirá la solicitud para aprobación. Puedes seguir el estado desde Mis requerimientos.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                text: 'Ver estado',
                icon: Icons.visibility_outlined,
                onPressed: () {
                  final req = state.requests.where((r) => r.number == number).firstOrNull;
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => RequestDetailScreen(requestId: req?.id ?? 0)),
                  );
                },
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                text: 'Volver al inicio',
                icon: Icons.home_outlined,
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RequestDetailScreen extends StatefulWidget {
  final int requestId;
  const RequestDetailScreen({super.key, required this.requestId});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  late Future<List<RequestItem>> _itemsFuture;

  @override
  void initState() {
    super.initState();
    _itemsFuture = context.read<AppState>().loadRequestItems(widget.requestId);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final req = state.requestById(widget.requestId);
    if (req == null) {
      return AppPage(
        title: 'Detalle de requerimiento',
        userName: user.name,
        child: const EmptyState(message: 'No se encontró el requerimiento.'),
      );
    }
    final steps = ['Solicitado', 'Autorizado', 'En preparación', 'Listo', 'Entregado'];
    final current = steps.indexOf(req.status);
    return AppPage(
      title: 'Detalle de requerimiento',
      userName: user.name,
      child: FutureBuilder<List<RequestItem>>(
        future: _itemsFuture,
        builder: (context, snapshot) {
          final items = snapshot.data ?? const <RequestItem>[];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                showAccent: true,
                accent: req.urgent ? AppColors.error : AppColors.requerimiento,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(req.number, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primary)),
                        const Spacer(),
                        StatusChip(req.status),
                      ],
                    ),
                    const SizedBox(height: 10),
                    InfoRow('Solicitante', req.requesterName),
                    InfoRow('Área', req.area),
                    InfoRow('Prioridad', req.priority, valueColor: req.urgent ? AppColors.error : AppColors.text),
                    InfoRow('Fecha', shortDateTime(req.createdAt)),
                    if (req.reason.isNotEmpty) InfoRow('Motivo', req.reason),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Seguimiento', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    if (req.status == 'Rechazado')
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
                        child: Row(
                          children: [
                            const Icon(Icons.cancel_outlined, color: AppColors.error, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text('Rechazado: ${req.rejectionReason}', style: const TextStyle(fontSize: 12, color: AppColors.error))),
                          ],
                        ),
                      )
                    else
                      StatusTimeline(steps: steps, current: current < 0 ? 0 : current),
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
                    else if (items.isEmpty)
                      const Text('Sin productos.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary))
                    else
                      ...items.map((i) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(i.productName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                      Text(
                                        'Pedido: ${i.requestedQty.toStringAsFixed(0)} ${i.unit} · Aprobado: ${i.approvedQty.toStringAsFixed(0)} · Entregado: ${i.deliveredQty.toStringAsFixed(0)}',
                                        style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (user.isManager && req.status == 'Solicitado') ...[
                PrimaryButton(
                  text: 'Aprobar requerimiento',
                  icon: Icons.check,
                  color: AppColors.success,
                  onPressed: () async {
                    final ok = await showConfirmDialog(
                      context,
                      title: '¿Aprobar requerimiento?',
                      message: '${req.number} · ${req.requesterName}\nLos productos pasarán a Almacén.',
                      confirmText: 'Aprobar',
                    );
                    if (ok) {
                      await context.read<AppState>().approveRequest(req.id);
                      if (context.mounted) showToast(context, 'Requerimiento aprobado');
                    }
                  },
                ),
                const SizedBox(height: 10),
                SecondaryButton(
                  text: 'Rechazar',
                  icon: Icons.close,
                  color: AppColors.error,
                  onPressed: () => _reject(context, req),
                ),
              ],
              if (user.isWarehouse && ['Autorizado', 'En preparación', 'Listo'].contains(req.status)) ...[
                PrimaryButton(
                  text: 'Atender requerimiento',
                  icon: Icons.inventory_2_outlined,
                  color: AppColors.almacen,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AttendRequestScreen(requestId: req.id)),
                  ),
                ),
              ],
              if (user.id == req.requesterId && req.status == 'Solicitado') ...[
                SecondaryButton(
                  text: 'Cancelar requerimiento',
                  color: AppColors.error,
                  onPressed: () async {
                    final ok = await showConfirmDialog(
                      context,
                      title: '¿Cancelar requerimiento?',
                      message: 'El requerimiento quedará anulado y no se podrá recuperar.',
                      confirmText: 'Cancelar requerimiento',
                      danger: true,
                    );
                    if (ok) {
                      await context.read<AppState>().updateRequestStatus(req.id, 'Cancelado');
                      if (context.mounted) showToast(context, 'Requerimiento cancelado');
                    }
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _reject(BuildContext context, Requerimiento req) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rechazar requerimiento'),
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
      await context.read<AppState>().approveRequest(req.id, reject: true, reason: controller.text.trim());
      if (context.mounted) showToast(context, 'Requerimiento rechazado');
    }
  }
}
