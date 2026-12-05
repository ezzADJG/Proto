import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../metrics_assistant.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'assets.dart';
import 'finance.dart';
import 'metrics_assistant.dart';
import 'purchases.dart';
import 'requests.dart';
import 'warehouse.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final stats = state.stats;
    final pendingReqs = state.requests.where((r) => r.status == 'Solicitado').toList();
    final pendingPurchases = state.purchases.where((p) => p.status == 'Solicitud').toList();
    final alerts = _alerts(context, state);
    return AppPage(
      title: 'Dashboard',
      userName: user.name,
      child: RefreshIndicator(
        onRefresh: () => context.read<AppState>().syncNow(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                const Expanded(child: Text('Panel gerencial', style: AppText.section)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(20)),
                  child: const Text('Este mes', style: TextStyle(fontSize: 10.5, color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: KpiCard(label: 'Asistencia registrada', value: '${(stats['attendancePct'] as num? ?? 0).toStringAsFixed(0)}%', icon: Icons.fingerprint, color: AppColors.personal, hint: 'meta 95%')),
                const SizedBox(width: 10),
                Expanded(child: KpiCard(label: 'Exactitud inventario', value: '${(stats['inventoryPct'] as num? ?? 0).toStringAsFixed(0)}%', icon: Icons.inventory_2_outlined, color: AppColors.almacen, hint: 'meta 98%')),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: KpiCard(label: 'Vehículos con desviación', value: '${stats['deviationCount'] ?? 0} de 6', icon: Icons.local_gas_station_outlined, color: AppColors.activo, hint: 'consumo')),
                const SizedBox(width: 10),
                Expanded(child: KpiCard(label: 'Adopción digital', value: '${(stats['adoptionPct'] as num? ?? 0).toStringAsFixed(0)}%', icon: Icons.phonelink_setup, color: AppColors.dashboard, hint: 'registros')),
              ],
            ),
            if (user.isManager) ...[
              const SizedBox(height: 12),
              ModuleTile(
                title: 'Consultar métricas',
                subtitle: 'Pregunta sobre los datos del Dashboard',
                icon: Icons.auto_awesome_outlined,
                color: AppColors.primary,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MetricsAssistantScreen(
                      openMetric: _openAssistantMetric,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text('Compras vs. requerimientos', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      Spacer(),
                      Text('últimas 4 semanas', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _barChart(stats),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _legend(AppColors.compras, 'Compras (S/)'),
                      const SizedBox(width: 16),
                      _legend(AppColors.requerimiento, 'Requerimientos'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Center(
                    child: Text(
                      'Altura relativa a la semana de mayor actividad de cada serie',
                      style: TextStyle(fontSize: 9.5, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Por pagar', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Text(money((stats['payable'] as num? ?? 0)), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.finanzas)),
                        const Text('compras aprobadas/recibidas', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Stock bajo', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Text('${stats['lowStock'] ?? 0}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.warning)),
                        const Text('productos bajo el mínimo', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SectionTitle(
              'Aprobaciones pendientes',
              action: Text('${pendingReqs.length + pendingPurchases.length}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ),
            const SizedBox(height: 8),
            if (pendingReqs.isEmpty && pendingPurchases.isEmpty)
              const AppCard(
                child: Row(
                  children: [
                    Icon(Icons.task_alt, color: AppColors.success),
                    SizedBox(width: 8),
                    Text('Todo al día. No hay aprobaciones pendientes.', style: TextStyle(fontSize: 12)),
                  ],
                ),
              )
            else ...[
              ...pendingReqs.take(3).map((r) => AppCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RequestDetailScreen(requestId: r.id))),
                    child: Row(
                      children: [
                        const Icon(Icons.assignment_outlined, color: AppColors.requerimiento, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${r.number} · ${r.requesterName}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                              Text('${r.itemCount} productos · ${r.area}', style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                      ],
                    ),
                  )),
              ...pendingPurchases.take(3).map((p) => AppCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PurchaseDetailScreen(purchaseId: p.id))),
                    child: Row(
                      children: [
                        const Icon(Icons.shopping_cart_outlined, color: AppColors.compras, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${p.number} · ${p.supplierName}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                              Text('${money(p.total)} · ${p.documentLabel}', style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                      ],
                    ),
                  )),
              const SizedBox(height: 4),
              SecondaryButton(
                text: 'Ver todas las aprobaciones',
                icon: Icons.fact_check_outlined,
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ApprovalsScreen())),
              ),
            ],
            const SizedBox(height: 18),
            SectionTitle(
              'Finanzas',
              action: TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FinanceScreen())),
                child: const Text('Ver todo', style: TextStyle(fontSize: 12)),
              ),
            ),
            const SizedBox(height: 4),
            AppCard(
              padding: const EdgeInsets.all(12),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FinanceScreen())),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Por cobrar', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        const SizedBox(height: 2),
                        Text(money(state.financeSummary['receivable'] ?? 0), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.success)),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 34, color: AppColors.border.withValues(alpha: 0.6)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Por pagar', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        const SizedBox(height: 2),
                        Text(money(state.financeSummary['payable'] ?? 0), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.error)),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 34, color: AppColors.border.withValues(alpha: 0.6)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Caja', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        const SizedBox(height: 2),
                        Text(money(state.financeSummary['cash'] ?? 0), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionTitle(
              'Alertas',
              action: Text('${alerts.length}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ),
            const SizedBox(height: 8),
            if (alerts.isEmpty)
              const AppCard(child: Text('Sin alertas activas.', style: TextStyle(fontSize: 12)))
            else
              ...alerts.take(3).map((a) => AppCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    onTap: a.onTap,
                    child: Row(
                      children: [
                        Icon(a.icon, color: a.color, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                              Text(a.subtitle, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                      ],
                    ),
                  )),
            if (alerts.isNotEmpty) ...[
              const SizedBox(height: 4),
              SecondaryButton(
                text: 'Ver todas las alertas',
                icon: Icons.notification_important_outlined,
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AlertsScreen())),
              ),
            ],
            const SizedBox(height: 16),
            const Center(
              child: Text('Valores ilustrativos calculados con los datos de la demo.', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barChart(Map<String, dynamic> stats) {
    final purchases = (stats['purchasesByWeek'] as List? ?? []).map((e) => (e as num).toDouble()).toList();
    final requests = (stats['requestsByWeek'] as List? ?? []).map((e) => (e as num).toDouble()).toList();
    final maxPurchases = [...purchases, 1.0].reduce((a, b) => a > b ? a : b);
    final maxRequests = [...requests, 1.0].reduce((a, b) => a > b ? a : b);
    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(4, (i) {
          final p = i < purchases.length ? purchases[i] : 0.0;
          final r = i < requests.length ? requests[i] : 0.0;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: 12,
                      height: (p / maxPurchases * 80).clamp(4, 80),
                      decoration: BoxDecoration(color: AppColors.compras, borderRadius: const BorderRadius.vertical(top: Radius.circular(3))),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 12,
                      height: (r / maxRequests * 80).clamp(4, 80),
                      decoration: BoxDecoration(color: AppColors.requerimiento, borderRadius: const BorderRadius.vertical(top: Radius.circular(3))),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text('S${i + 1}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      children: [
        Container(width: 9, height: 9, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }

  List<_Alert> _alerts(BuildContext context, AppState state) {
    final alerts = <_Alert>[];
    for (final p in state.lowStock.take(3)) {
      alerts.add(_Alert(
        title: 'Stock bajo: ${p['name']}',
        subtitle: '${(p['stock'] as num).toStringAsFixed(0)} disponibles · mínimo ${(p['minStock'] as num).toStringAsFixed(0)}',
        icon: Icons.inventory_2_outlined,
        color: AppColors.warning,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p['id'] as int))),
      ));
    }
    for (final n in state.notifications.where((n) => n.type == 'consumo' && !n.read).take(2)) {
      alerts.add(_Alert(
        title: n.title,
        subtitle: n.body,
        icon: Icons.local_gas_station_outlined,
        color: AppColors.activo,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AlertsScreen())),
      ));
    }
    final today = DateTime.now();
    for (final a in state.assets) {
      final review = DateTime.tryParse(a.reviewExpiry);
      if (review != null && review.difference(today).inDays <= 60) {
        alerts.add(_Alert(
          title: 'Documento por vencer: ${a.plate}',
          subtitle: 'Revisión técnica vence ${shortDate(a.reviewExpiry)}',
          icon: Icons.description_outlined,
          color: AppColors.warning,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AssetDetailScreen(assetId: a.id))),
        ));
      }
    }
    return alerts;
  }
}

void _openAssistantMetric(BuildContext context, DashboardMetric metric) {
  final Widget? screen = switch (metric) {
    DashboardMetric.approvals => const ApprovalsScreen(),
    DashboardMetric.lowStock => const InventoryScreen(initialLowOnly: true),
    DashboardMetric.payable => const FinanceScreen(),
    DashboardMetric.inventoryAccuracy => null,
  };
  if (screen == null) {
    Navigator.of(context).pop();
    return;
  }
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
}

class _Alert {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _Alert({required this.title, required this.subtitle, required this.icon, required this.color, this.onTap});
}

class ApprovalsScreen extends StatelessWidget {
  const ApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final reqs = state.requests.where((r) => r.status == 'Solicitado').toList();
    final comps = state.purchases.where((p) => p.status == 'Solicitud').toList();
    return AppPage(
      title: 'Aprobaciones',
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (reqs.isEmpty && comps.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 60),
              child: EmptyState(message: 'No hay aprobaciones pendientes.', icon: Icons.task_alt),
            ),
          if (reqs.isNotEmpty) ...[
            SectionTitle('Requerimientos (${reqs.length})'),
            const SizedBox(height: 8),
            ...reqs.map((r) => AppCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  showAccent: true,
                  accent: r.urgent ? AppColors.error : AppColors.requerimiento,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(r.number, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
                          const Spacer(),
                          StatusChip(r.status, small: true),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('${r.requesterName} · ${r.area}', style: const TextStyle(fontSize: 12)),
                      Text('${r.itemCount} producto(s) · ${shortDate(r.createdAt)}', style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: SecondaryButton(
                              text: 'Ver detalle',
                              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RequestDetailScreen(requestId: r.id))),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: PrimaryButton(
                              text: 'Aprobar',
                              color: AppColors.success,
                              onPressed: () async {
                                final ok = await showConfirmDialog(
                                  context,
                                  title: '¿Aprobar requerimiento?',
                                  message: '${r.number} · ${r.requesterName}',
                                  confirmText: 'Aprobar',
                                );
                                if (ok) {
                                  await context.read<AppState>().approveRequest(r.id);
                                  if (context.mounted) showToast(context, 'Requerimiento aprobado');
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )),
          ],
          if (comps.isNotEmpty) ...[
            const SizedBox(height: 10),
            SectionTitle('Compras (${comps.length})'),
            const SizedBox(height: 8),
            ...comps.map((p) => AppCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  showAccent: true,
                  accent: AppColors.compras,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(p.number, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
                          const Spacer(),
                          StatusChip(p.status, small: true),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(p.supplierName, style: const TextStyle(fontSize: 12)),
                      Text('${money(p.total)} · ${p.documentLabel}', style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: SecondaryButton(
                              text: 'Ver detalle',
                              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PurchaseDetailScreen(purchaseId: p.id))),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: PrimaryButton(
                              text: 'Aprobar',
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
                          ),
                        ],
                      ),
                    ],
                  ),
                )),
          ],
        ],
      ),
    );
  }
}

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final today = DateTime.now();
    final docs = state.assets.where((a) {
      final review = DateTime.tryParse(a.reviewExpiry);
      final soat = DateTime.tryParse(a.soatExpiry);
      return (review != null && review.difference(today).inDays <= 90) || (soat != null && soat.difference(today).inDays <= 90);
    }).toList();
    return AppPage(
      title: 'Alertas',
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle('Stock bajo'),
          const SizedBox(height: 8),
          if (state.lowStock.isEmpty)
            const AppCard(child: Text('Sin productos bajo el mínimo.', style: TextStyle(fontSize: 12)))
          else
            ...state.lowStock.map((p) => AppCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p['id'] as int))),
                  child: Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined, color: AppColors.warning, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p['name'] as String, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
                            Text(
                              '${(p['stock'] as num).toStringAsFixed(0)} disponibles · mínimo ${(p['minStock'] as num).toStringAsFixed(0)} · ${p['location']}',
                              style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                    ],
                  ),
                )),
          const SizedBox(height: 18),
          const SectionTitle('Consumo de combustible'),
          const SizedBox(height: 8),
          if (state.notifications.where((n) => n.type == 'consumo').isEmpty)
            const AppCard(child: Text('Sin desviaciones de consumo.', style: TextStyle(fontSize: 12)))
          else
            ...state.notifications.where((n) => n.type == 'consumo').map((n) => AppCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.local_gas_station_outlined, color: AppColors.activo, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n.title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
                            Text(n.body, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      if (!n.read)
                        TextButton(
                          onPressed: () => context.read<AppState>().markNotificationRead(n.id),
                          child: const Text('Revisado', style: TextStyle(fontSize: 10.5)),
                        ),
                    ],
                  ),
                )),
          const SizedBox(height: 18),
          const SectionTitle('Documentos por vencer'),
          const SizedBox(height: 8),
          if (docs.isEmpty)
            const AppCard(child: Text('Sin documentos por vencer en los próximos 90 días.', style: TextStyle(fontSize: 12)))
          else
            ...docs.map((a) => AppCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AssetDetailScreen(assetId: a.id))),
                  child: Row(
                    children: [
                      const Icon(Icons.description_outlined, color: AppColors.warning, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${a.plate} · ${a.brand} ${a.model}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
                            Text('SOAT ${a.soatExpiry} · Revisión ${a.reviewExpiry}', style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                    ],
                  ),
                )),
          const SizedBox(height: 18),
          const SectionTitle('Pagos y cobros'),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              children: [
                InfoRow('Por pagar', money((state.stats['payable'] as num? ?? 0)), valueColor: AppColors.finanzas, bold: true),
                const InfoRow('Por cobrar', 'S/ 0.00', valueColor: AppColors.success),
                const InfoRow('Planillas pendientes', '0'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ModulePlaceholderScreen extends StatelessWidget {
  final String title;
  const ModulePlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return AppPage(
      title: title,
      userName: state.currentUser?.name,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(color: moduleColor(title).withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(Icons.construction_outlined, size: 48, color: moduleColor(title)),
              ),
              const SizedBox(height: 16),
              Text('$title · siguiente iteración', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              const Text(
                'Este módulo está planificado para la siguiente entrega. Los 6 flujos principales ya están disponibles: acceso, asistencia, requerimiento, compras, vehículo y dashboard.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 18),
              SecondaryButton(
                text: 'Volver',
                icon: Icons.arrow_back,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
