import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  int _tab = 0; // 0 = por pagar, 1 = por cobrar

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final summary = state.financeSummary;
    final docs = state.finance.where((d) => d.kind == (_tab == 0 ? 'pagar' : 'cobrar')).toList();

    return AppPage(
      title: 'Finanzas',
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
                    label: 'Por pagar',
                    value: money(summary['payable'] ?? 0),
                    icon: Icons.arrow_upward,
                    color: AppColors.finanzas,
                    hint: 'proveedores',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: KpiCard(
                    label: 'Por cobrar',
                    value: money(summary['receivable'] ?? 0),
                    icon: Icons.arrow_downward,
                    color: AppColors.success,
                    hint: 'clientes',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: KpiCard(
                    label: 'Saldo de caja',
                    value: money(summary['cash'] ?? 0),
                    icon: Icons.account_balance_wallet_outlined,
                    color: AppColors.primary,
                    hint: 'ingresos - egresos',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: KpiCard(
                    label: 'Documentos vencidos',
                    value: '${summary['overdue'] ?? 0}',
                    icon: Icons.error_outline,
                    color: AppColors.error,
                    hint: 'requieren acción',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
              ),
              child: Row(
                children: [
                  _tabButton('Por pagar', 0, Icons.upload_outlined),
                  _tabButton('Por cobrar', 1, Icons.download_outlined),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionTitle(
              _tab == 0 ? 'Cuentas por pagar' : 'Cuentas por cobrar',
              action: Text(
                '${docs.length} documentos',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 10),
            if (docs.isEmpty)
              const EmptyState(
                message: 'No hay documentos en esta bandeja.',
                icon: Icons.receipt_long_outlined,
              )
            else
              ...docs.map((d) => _docCard(context, d)),
            const SizedBox(height: 18),
            const SectionTitle('Movimientos de caja'),
            const SizedBox(height: 10),
            if (state.cash.isEmpty)
              const EmptyState(message: 'Aún no hay movimientos de caja.', icon: Icons.swap_vert)
            else
              ...state.cash.map((m) => _cashCard(m)),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Al registrar un pago o cobro se actualiza la caja y la venta vinculada.',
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
            color: selected ? AppColors.finanzas : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: selected ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                text,
                style: TextStyle(
                  fontSize: 12,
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

  Widget _docCard(BuildContext context, FinanceDoc doc) {
    final overdue = doc.isOverdue || doc.status == 'Vencido';
    final color = doc.isSettled
        ? AppColors.success
        : (overdue ? AppColors.error : AppColors.finanzas);
    final dueLabel = doc.isSettled
        ? 'Liquidado ${shortDate(doc.settledAt)}'
        : (overdue ? 'Venció ${shortDate(doc.dueDate)}' : 'Vence ${shortDate(doc.dueDate)}');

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
                  doc.isPayable ? Icons.upload_outlined : Icons.download_outlined,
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
                          doc.number,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        StatusChip(overdue && !doc.isSettled ? 'Vencido' : doc.status, small: true),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      doc.counterparty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                money(doc.amount),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            doc.concept,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                doc.isSettled ? Icons.check_circle_outline : Icons.event_outlined,
                size: 14,
                color: color,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  doc.isSettled && doc.method.isNotEmpty
                      ? '$dueLabel · ${doc.method}'
                      : dueLabel,
                  style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
                ),
              ),
              if (!doc.isSettled)
                SecondaryButton(
                  text: doc.isPayable ? 'Registrar pago' : 'Registrar cobro',
                  icon: Icons.payments_outlined,
                  color: color,
                  onPressed: () => _settle(context, doc),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cashCard(CashMovement m) {
    final color = m.isIncome ? AppColors.success : AppColors.error;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              m.isIncome ? Icons.south_west : Icons.north_east,
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.concept,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  '${shortDate(m.date)}${m.document.isEmpty ? '' : ' · ${m.document}'}',
                  style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${m.isIncome ? '+' : '-'} ${money(m.amount)}',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }

  Future<void> _settle(BuildContext context, FinanceDoc doc) async {
    final ok = await showConfirmDialog(
      context,
      title: doc.isPayable ? '¿Registrar pago?' : '¿Registrar cobro?',
      message:
          '${doc.number} · ${doc.counterparty}\n${money(doc.amount)} se registrará en la caja.',
      confirmText: doc.isPayable ? 'Pagar' : 'Cobrar',
    );
    if (!ok || !context.mounted) return;
    await context.read<AppState>().settleFinance(doc.id);
    if (!context.mounted) return;
    showToast(
      context,
      doc.isPayable ? 'Pago registrado y caja actualizada.' : 'Cobro registrado y caja actualizada.',
    );
  }
}
