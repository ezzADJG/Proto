import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'assets.dart';
import 'attendance.dart';
import 'dashboard.dart';
import 'finance.dart';
import 'maintenance.dart';
import 'purchases.dart';
import 'requests.dart';
import 'sales.dart';
import 'warehouse.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onTab: (i) => setState(() => _index = i)),
          const PendingScreen(),
          const NotificationsScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: state.pendingTotal > 0,
                label: Text('${state.pendingTotal}'),
                child: const Icon(Icons.pending_actions_outlined),
              ),
              activeIcon: Badge(
                isLabelVisible: state.pendingTotal > 0,
                label: Text('${state.pendingTotal}'),
                child: const Icon(Icons.pending_actions),
              ),
              label: 'Pendientes',
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: state.unreadNotifications > 0,
                label: Text('${state.unreadNotifications}'),
                child: const Icon(Icons.notifications_outlined),
              ),
              activeIcon: Badge(
                isLabelVisible: state.unreadNotifications > 0,
                label: Text('${state.unreadNotifications}'),
                child: const Icon(Icons.notifications),
              ),
              label: 'Notificaciones',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onTab;
  const HomeScreen({super.key, required this.onTab});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final firstName = user.name.split(' ').first;
    return AppPage(
      title: 'Inicio',
      subScreen: false,
      userName: user.name,
      onMenu: () => _showMenu(context),
      child: RefreshIndicator(
        onRefresh: () => context.read<AppState>().syncNow(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (state.offlineMode)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: OfflineBanner(pending: 0),
              ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola, $firstName',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${user.role} · ${user.area}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    DateFormat('EEE d MMM', 'es').format(DateTime.now()),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const SectionTitle('Accesos rápidos'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _quickAction(
                    context,
                    icon: Icons.fingerprint,
                    label: 'Marcar\nasistencia',
                    color: AppColors.personal,
                    onTap: () => _push(context, const AttendanceScreen()),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _quickAction(
                    context,
                    icon: Icons.add_circle_outline,
                    label: 'Nuevo\nrequerimiento',
                    color: AppColors.requerimiento,
                    onTap: () => _push(context, const NewRequestScreen()),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _quickAction(
                    context,
                    icon: Icons.pending_actions,
                    label: 'Pendientes',
                    color: AppColors.warning,
                    badge: state.pendingTotal,
                    onTap: () => onTab(1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            SectionTitle(
              'Módulos',
              action: Text(
                '${state.modules.length} disponibles',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 10),
            ...state.modules.map((m) {
              final info = _moduleInfo(m);
              return ModuleTile(
                title: m,
                subtitle: info.subtitle,
                icon: info.icon,
                color: info.color,
                count: _moduleCount(state, m),
                onTap: () => _openModule(context, m),
              );
            }),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'GAALDADI · versión demo local',
                style: TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int? _moduleCount(AppState state, String module) {
    if (module == 'Aprobaciones') return state.pendingTotal;
    if (module == 'Compras') return state.pendingPurchasesForMe;
    if (module == 'Requerimiento') return state.pendingRequestsForMe;
    if (module == 'Almacén') {
      return state.requests
          .where(
            (r) =>
                r.status == 'Autorizado' ||
                r.status == 'En preparación' ||
                r.status == 'Listo',
          )
          .length;
    }
    return null;
  }

  _ModuleInfo _moduleInfo(String module) {
    switch (module) {
      case 'Dashboard':
        return const _ModuleInfo(
          Icons.insights,
          AppColors.dashboard,
          'KPIs y alertas del negocio',
        );
      case 'Aprobaciones':
        return const _ModuleInfo(
          Icons.fact_check_outlined,
          AppColors.primary,
          'Requerimientos y compras pendientes',
        );
      case 'Compras':
        return const _ModuleInfo(
          Icons.shopping_cart_outlined,
          AppColors.compras,
          'Registro, aprobación y recepción',
        );
      case 'Requerimiento':
        return const _ModuleInfo(
          Icons.assignment_outlined,
          AppColors.requerimiento,
          'Pide materiales en 3 pasos',
        );
      case 'Almacén':
        return const _ModuleInfo(
          Icons.warehouse_outlined,
          AppColors.almacen,
          'Stock, entregas y conteo',
        );
      case 'Control de Activo':
        return const _ModuleInfo(
          Icons.local_shipping_outlined,
          AppColors.activo,
          'Vehículos, viajes y combustible',
        );
      case 'Personal':
        return const _ModuleInfo(
          Icons.badge_outlined,
          AppColors.personal,
          'Asistencia, horas y boletas',
        );
      case 'Finanzas':
        return const _ModuleInfo(
          Icons.account_balance_outlined,
          AppColors.finanzas,
          'Por pagar, por cobrar y caja',
        );
      case 'Ventas':
        return const _ModuleInfo(
          Icons.trending_up,
          AppColors.ventas,
          'Servicios, despachos y cobros',
        );
      case 'Mantenimiento':
        return const _ModuleInfo(
          Icons.build_outlined,
          AppColors.mantenimiento,
          'Órdenes preventivas y correctivas',
        );
      default:
        return const _ModuleInfo(Icons.apps, AppColors.primary, '');
    }
  }

  void _openModule(BuildContext context, String module) {
    Widget page;
    switch (module) {
      case 'Dashboard':
        page = const DashboardScreen();
      case 'Aprobaciones':
        page = const ApprovalsScreen();
      case 'Compras':
        page = const PurchasesScreen();
      case 'Requerimiento':
        page = const RequestsScreen();
      case 'Almacén':
        page = const WarehouseScreen();
      case 'Control de Activo':
        page = const AssetsScreen();
      case 'Personal':
        page = const PersonalScreen();
      case 'Finanzas':
        page = const FinanceScreen();
      case 'Ventas':
        page = const SalesScreen();
      case 'Mantenimiento':
        page = const MaintenanceScreen();
      default:
        page = ModulePlaceholderScreen(title: module);
    }
    _push(context, page);
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Widget _quickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    int badge = 0,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                if (badge > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$badge',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10.5,
                height: 1.2,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMenu(BuildContext context) {
    final state = context.read<AppState>();
    final user = state.currentUser!;
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  AvatarCircle(name: user.name, size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${user.role} · ${user.area}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ListTile(
                leading: const Icon(
                  Icons.person_outline,
                  color: AppColors.primary,
                ),
                title: const Text('Perfil'),
                onTap: () {
                  Navigator.pop(ctx);
                  onTab(3);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.notifications_outlined,
                  color: AppColors.primary,
                ),
                title: const Text('Notificaciones'),
                onTap: () {
                  Navigator.pop(ctx);
                  onTab(2);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.help_outline,
                  color: AppColors.primary,
                ),
                title: const Text('Ayuda'),
                onTap: () {
                  Navigator.pop(ctx);
                  showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Ayuda'),
                      content: const Text(
                        'Usa los accesos rápidos para marcar asistencia o crear un requerimiento. Cada módulo muestra solo lo que tu rol puede hacer.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Entendido'),
                        ),
                      ],
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.error),
                title: const Text(
                  'Cerrar sesión',
                  style: TextStyle(color: AppColors.error),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  final ok = await showConfirmDialog(
                    context,
                    title: '¿Cerrar sesión?',
                    message:
                        'Tus registros guardados en el equipo se conservan.',
                    confirmText: 'Cerrar sesión',
                    danger: true,
                  );
                  if (ok) await state.logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleInfo {
  final IconData icon;
  final Color color;
  final String subtitle;
  const _ModuleInfo(this.icon, this.color, this.subtitle);
}

class PendingScreen extends StatelessWidget {
  const PendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final reqs = state.requests.where((r) {
      if (user.isManager) return r.status == 'Solicitado';
      if (user.isWarehouse)
        return ['Autorizado', 'En preparación', 'Listo'].contains(r.status);
      return false;
    }).toList();
    final comps = state.purchases.where((p) {
      if (user.isManager) return p.status == 'Solicitud';
      if (user.isWarehouse) return p.status == 'Aprobado';
      return false;
    }).toList();

    return AppPage(
      title: 'Pendientes',
      subScreen: false,
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (reqs.isEmpty && comps.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 60),
              child: EmptyState(
                message: 'No tienes pendientes por ahora.',
                icon: Icons.task_alt,
              ),
            ),
          if (reqs.isNotEmpty) ...[
            SectionTitle('Requerimientos (${reqs.length})'),
            const SizedBox(height: 10),
            ...reqs.map(
              (r) => AppCard(
                margin: const EdgeInsets.only(bottom: 10),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => user.isWarehouse
                        ? AttendRequestScreen(requestId: r.id)
                        : RequestDetailScreen(requestId: r.id),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.requerimiento.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.assignment_outlined,
                        color: AppColors.requerimiento,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${r.number} · ${r.requesterName}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${r.itemCount} productos · ${r.area}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusChip(r.status, small: true),
                  ],
                ),
              ),
            ),
          ],
          if (comps.isNotEmpty) ...[
            const SizedBox(height: 8),
            SectionTitle('Compras (${comps.length})'),
            const SizedBox(height: 10),
            ...comps.map(
              (p) => AppCard(
                margin: const EdgeInsets.only(bottom: 10),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => user.isWarehouse
                        ? ReceivePurchaseScreen(purchaseId: p.id)
                        : PurchaseDetailScreen(purchaseId: p.id),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.compras.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.shopping_cart_outlined,
                        color: AppColors.compras,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${p.number} · ${p.supplierName}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${p.itemCount} productos · ${money(p.total)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusChip(p.status, small: true),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final list = state.notifications;
    return AppPage(
      title: 'Notificaciones',
      subScreen: false,
      userName: user.name,
      trailing: IconButton(
        tooltip: 'Marcar todas como leídas',
        onPressed: list.isEmpty
            ? null
            : () => context.read<AppState>().markAllNotificationsRead(),
        icon: const Icon(Icons.done_all, color: Colors.white),
      ),
      child: list.isEmpty
          ? const EmptyState(
              message: 'No tienes notificaciones.',
              icon: Icons.notifications_none,
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final n in list)
                  AppCard(
                    margin: const EdgeInsets.only(bottom: 10),
                    onTap: () {
                      context.read<AppState>().markNotificationRead(n.id);
                      showDialog<void>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text(n.title),
                          content: Text(n.body),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cerrar'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: _notifColor(n.type).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            _notifIcon(n.type),
                            color: _notifColor(n.type),
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      n.title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: n.read
                                            ? FontWeight.w500
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (!n.read)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                n.body,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                shortDateTime(n.createdAt),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  IconData _notifIcon(String type) {
    switch (type) {
      case 'requerimiento':
        return Icons.assignment_outlined;
      case 'compra':
        return Icons.shopping_cart_outlined;
      case 'stock':
        return Icons.inventory_2_outlined;
      case 'consumo':
        return Icons.local_gas_station_outlined;
      case 'activo':
        return Icons.local_shipping_outlined;
      case 'finanzas':
        return Icons.account_balance_wallet_outlined;
      case 'ventas':
        return Icons.trending_up;
      case 'mantenimiento':
        return Icons.build_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  Color _notifColor(String type) {
    switch (type) {
      case 'requerimiento':
        return AppColors.requerimiento;
      case 'compra':
        return AppColors.compras;
      case 'stock':
        return AppColors.warning;
      case 'consumo':
        return AppColors.activo;
      case 'activo':
        return AppColors.activo;
      case 'finanzas':
        return AppColors.finanzas;
      case 'ventas':
        return AppColors.ventas;
      case 'mantenimiento':
        return AppColors.mantenimiento;
      default:
        return AppColors.primary;
    }
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    return AppPage(
      title: 'Perfil',
      subScreen: false,
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                AvatarCircle(name: user.name, size: 72),
                const SizedBox(height: 12),
                Text(
                  user.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${user.role} · ${user.area}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '@${user.username}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.lock_outline,
                    color: AppColors.primary,
                  ),
                  title: const Text('Cambiar contraseña o PIN'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Cambiar contraseña o PIN'),
                      content: const Text(
                        'Por seguridad, el administrador gestiona el cambio de credenciales. Solicítalo en Administración.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Entendido'),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.help_outline,
                    color: AppColors.primary,
                  ),
                  title: const Text('Ayuda y videos cortos'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Ayuda'),
                      content: const Text(
                        '1. Marca tu asistencia al llegar y al salir.\n2. Pide materiales desde Requerimiento.\n3. Revisa tus notificaciones y pendientes.\n4. Si no hay señal, tus registros se guardan y sincronizan después.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cerrar'),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.restart_alt,
                    color: AppColors.warning,
                  ),
                  title: const Text('Restablecer datos de demo'),
                  subtitle: const Text(
                    'Vuelve a cargar los datos iniciales',
                    style: TextStyle(fontSize: 11),
                  ),
                  onTap: () async {
                    final ok = await showConfirmDialog(
                      context,
                      title: '¿Restablecer datos?',
                      message: 'Se borrarán los registros creados y se cargarán los datos de ejemplo.',
                      confirmText: 'Restablecer',
                      danger: true,
                    );
                    if (ok) await context.read<AppState>().resetDemo();
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout, color: AppColors.error),
                  title: const Text(
                    'Cerrar sesión',
                    style: TextStyle(color: AppColors.error),
                  ),
                  onTap: () async {
                    final ok = await showConfirmDialog(
                      context,
                      title: '¿Cerrar sesión?',
                      message:
                          'Tus registros guardados en el equipo se conservan.',
                      confirmText: 'Cerrar sesión',
                      danger: true,
                    );
                    if (ok) await state.logout();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Column(
              children: [
                BrandLogo(symbolOnly: true, height: 44),
                SizedBox(height: 8),
                Text(
                  'GAALDADI 1.0.1 · demo',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
