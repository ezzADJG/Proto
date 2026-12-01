import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  int _tab = 0; // 0 = pendientes, 1 = despachadas, 2 = cobradas

  static const _tabs = ['Pendientes', 'Despachadas', 'Cobradas'];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final list = state.sales.where((s) {
      switch (_tab) {
        case 0:
          return s.status == 'Pendiente';
        case 1:
          return s.status == 'Despachado';
        default:
          return s.status == 'Cobrado';
      }
    }).toList();
    final total = state.sales.fold<num>(0, (sum, s) => sum + s.amount);

    return AppPage(
      title: 'Ventas',
      userName: user.name,
      child: RefreshIndicator(
        onRefresh: () => context.read<AppState>().refreshAll(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: KpiCard(
                    label: 'Ventas del mes',
                    value: money(state.monthlySales),
                    icon: Icons.trending_up,
                    color: AppColors.ventas,
                    hint: 'facturado',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: KpiCard(
                    label: 'Por despachar',
                    value: '${state.pendingSales}',
                    icon: Icons.local_shipping_outlined,
                    color: AppColors.warning,
                    hint: 'servicios',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AppColors.ventas.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      color: AppColors.ventas,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Cartera de servicios',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${state.sales.length} ventas registradas · ${money(total)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < _tabs.length; i++)
                    _tabButton(_tabs[i], i),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionTitle(
              'Ventas ${_tabs[_tab].toLowerCase()}',
              action: Text(
                '${list.length} registros',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 10),
            if (list.isEmpty)
              const EmptyState(
                message: 'No hay ventas en esta bandeja.',
                icon: Icons.point_of_sale_outlined,
              )
            else
              ...list.map((s) => _saleCard(context, s)),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Al despachar se genera la cuenta por cobrar en Finanzas.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String text, int index) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.ventas : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _saleCard(BuildContext context, Sale sale) {
    final color = sale.status == 'Cobrado'
        ? AppColors.success
        : (sale.status == 'Despachado' ? AppColors.primary : AppColors.warning);
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      showAccent: true,
      accent: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  sale.isCollected
                      ? Icons.price_check_outlined
                      : Icons.handshake_outlined,
                  color: color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          sale.number,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        StatusChip(sale.status, small: true),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sale.client,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                money(sale.amount),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${sale.service} · ${_qty(sale.quantity)} ${sale.unit}',
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.event_outlined, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  sale.isCollected
                      ? 'Cobrada ${shortDate(sale.collectedAt)}'
                      : (sale.status == 'Despachado'
                          ? 'Despachada ${shortDate(sale.dispatchedAt)}'
                          : 'Emitida ${shortDate(sale.date)}'),
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ),
              if (sale.status == 'Pendiente')
                SecondaryButton(
                  text: 'Despachar',
                  icon: Icons.local_shipping_outlined,
                  color: AppColors.ventas,
                  onPressed: () => _dispatch(context, sale),
                ),
              if (sale.status == 'Despachado')
                SecondaryButton(
                  text: 'Cobrar',
                  icon: Icons.payments_outlined,
                  color: AppColors.success,
                  onPressed: () => _collect(context, sale),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _qty(double value) =>
      value == value.roundToDouble() ? '${value.toInt()}' : value.toStringAsFixed(2);

  Future<void> _dispatch(BuildContext context, Sale sale) async {
    final ok = await showConfirmDialog(
      context,
      title: '¿Despachar venta?',
      message:
          '${sale.number} · ${sale.client}\nSe genera la cuenta por cobrar por ${money(sale.amount)}.',
      confirmText: 'Despachar',
    );
    if (!ok || !context.mounted) return;
    await context.read<AppState>().dispatchSale(sale.id);
    if (!context.mounted) return;
    showToast(context, 'Venta despachada y cuenta por cobrar generada.');
  }

  Future<void> _collect(BuildContext context, Sale sale) async {
    final ok = await showConfirmDialog(
      context,
      title: '¿Registrar cobro?',
      message:
          '${sale.number} · ${sale.client}\n${money(sale.amount)} ingresarán a la caja.',
      confirmText: 'Cobrar',
    );
    if (!ok || !context.mounted) return;
    await context.read<AppState>().collectSale(sale.id);
    if (!context.mounted) return;
    showToast(context, 'Cobro registrado y caja actualizada.');
  }
}
