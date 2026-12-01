import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  int _tab = 0; // 0 = abiertos, 1 = completados

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final open = state.maintenance.where((m) => !m.isDone).toList();
    final done = state.maintenance.where((m) => m.isDone).toList();
    final list = _tab == 0 ? open : done;
    final inShop = state.assets.where((a) => a.status == 'En mantenimiento').length;

    return AppPage(
      title: 'Mantenimiento',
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
                    label: 'Programados',
                    value: '${state.scheduledMaintenance}',
                    icon: Icons.event_available_outlined,
                    color: AppColors.mantenimiento,
                    hint: 'por iniciar',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: KpiCard(
                    label: 'En proceso',
                    value: '${state.activeMaintenance}',
                    icon: Icons.build_circle_outlined,
                    color: AppColors.warning,
                    hint: '$inShop en taller',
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
                      color: AppColors.mantenimiento.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.payments_outlined,
                      color: AppColors.mantenimiento,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Costo del mes',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${money(state.monthMaintenanceCost)} en órdenes completadas',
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
                  _tabButton('Órdenes abiertas', 0, Icons.build_outlined),
                  _tabButton('Historial', 1, Icons.history),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionTitle(
              _tab == 0 ? 'Órdenes abiertas' : 'Órdenes completadas',
              action: Text(
                '${list.length} órdenes',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 10),
            if (list.isEmpty)
              EmptyState(
                message: _tab == 0
                    ? 'No hay mantenimientos pendientes.'
                    : 'Aún no hay órdenes completadas.',
                icon: Icons.handyman_outlined,
              )
            else
              ...list.map((o) => _orderCard(context, o, state)),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Al iniciar una orden el activo pasa a mantenimiento; al completarla vuelve a disponible.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String text, int index, IconData icon) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.mantenimiento : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                text,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _orderCard(BuildContext context, MaintenanceOrder order, AppState state) {
    final asset = state.assets.where((a) => a.id == order.assetId).firstOrNull;
    final tech = state.users.where((u) => u.id == order.technicianId).firstOrNull;
    final color = order.isDone
        ? AppColors.success
        : (order.status == 'En proceso' ? AppColors.warning : AppColors.mantenimiento);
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
                  order.isDone ? Icons.check_circle_outline : Icons.build_outlined,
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
                          order.number,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        StatusChip(order.status, small: true),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      asset == null
                          ? 'Activo #${order.assetId}'
                          : '${asset.plate} · ${asset.brand} ${asset.model}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (order.cost > 0)
                Text(
                  money(order.cost),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${order.type} · ${order.description}',
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.event_outlined, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  order.isDone
                      ? 'Completado ${shortDate(order.completedAt)}'
                      : 'Programado ${shortDate(order.scheduledDate)}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ),
              if (order.status == 'Programado')
                SecondaryButton(
                  text: 'Iniciar',
                  icon: Icons.play_arrow_outlined,
                  color: AppColors.mantenimiento,
                  onPressed: () => _start(context, order),
                ),
              if (order.status == 'En proceso')
                SecondaryButton(
                  text: 'Completar',
                  icon: Icons.done_all,
                  color: AppColors.success,
                  onPressed: () => _complete(context, order),
                ),
            ],
          ),
          if (tech != null) ...[
            const SizedBox(height: 6),
            Text(
              'Técnico: ${tech.name}',
              style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _start(BuildContext context, MaintenanceOrder order) async {
    final ok = await showConfirmDialog(
      context,
      title: '¿Iniciar mantenimiento?',
      message:
          '${order.number} · ${order.description}\nEl activo pasará a "En mantenimiento".',
      confirmText: 'Iniciar',
    );
    if (!ok || !context.mounted) return;
    await context.read<AppState>().startMaintenance(order.id);
    if (!context.mounted) return;
    showToast(context, 'Orden iniciada. El activo quedó en mantenimiento.');
  }

  Future<void> _complete(BuildContext context, MaintenanceOrder order) async {
    final costController = TextEditingController(
      text: order.cost > 0 ? order.cost.toStringAsFixed(2) : '',
    );
    final notesController = TextEditingController(text: order.notes);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Completar mantenimiento'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: costController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Costo (S/)',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Observaciones',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Completar'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final cost = double.tryParse(costController.text.replaceAll(',', '.'));
    await context.read<AppState>().completeMaintenance(
      order.id,
      cost: cost,
      notes: notesController.text.trim(),
    );
    if (!context.mounted) return;
    showToast(context, 'Orden completada. El activo volvió a disponible.');
  }
}
