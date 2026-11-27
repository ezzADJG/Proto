import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class PersonalScreen extends StatelessWidget {
  const PersonalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final att = state.attendanceToday;
    return AppPage(
      title: 'Personal',
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            showAccent: true,
            accent: AppColors.personal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.personal.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.fingerprint,
                        color: AppColors.personal,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Asistencia de hoy',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            att == null
                                ? 'Aún no marcas tu ingreso'
                                : 'Ingreso ${timeOnly(att.checkIn)} · Salida ${att.checkOut == null ? 'pendiente' : timeOnly(att.checkOut)}',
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
                PrimaryButton(
                  text: att == null
                      ? 'Marcar ingreso'
                      : (att.checkOut == null
                            ? 'Marcar salida'
                            : 'Asistencia completa'),
                  icon: att == null
                      ? Icons.login
                      : (att.checkOut == null ? Icons.logout : Icons.check),
                  color: att == null
                      ? AppColors.success
                      : (att.checkOut == null
                            ? AppColors.error
                            : AppColors.textSecondary),
                  onPressed: att != null && att.checkOut != null
                      ? null
                      : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AttendanceScreen(),
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ModuleTile(
            title: 'Mis horas',
            subtitle: 'Días trabajados, horas normales y extras',
            icon: Icons.schedule_outlined,
            color: AppColors.personal,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyHoursScreen()),
            ),
          ),
          ModuleTile(
            title: 'Mis boletas',
            subtitle: 'Consulta y descarga tus boletas',
            icon: Icons.receipt_long_outlined,
            color: AppColors.finanzas,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyPayslipsScreen()),
            ),
          ),
          ModuleTile(
            title: 'Solicitar permiso u hora extra',
            subtitle: 'Enviar solicitud a tu jefe',
            icon: Icons.event_available_outlined,
            color: AppColors.warning,
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Solicitud enviada'),
                content: const Text(
                  'Tu solicitud de permiso quedó registrada para revisión del jefe de área. (Flujo P2)',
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
        ],
      ),
    );
  }
}

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late Timer _timer;
  DateTime _now = DateTime.now();
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _mark(String type) async {
    final state = context.read<AppState>();
    setState(() => _working = true);
    try {
      await state.markAttendance(type);
      if (!mounted) return;
      final label = type == 'in' ? 'ingreso' : 'salida';
      final time = DateFormat('HH:mm').format(DateTime.now());
      showToast(
        context,
        state.offlineMode
            ? 'Guardado en el equipo. Se enviará al volver la señal.'
            : 'Listo, $label $time',
      );
    } catch (e) {
      if (!mounted) return;
      showToast(
        context,
        e.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final att = state.attendanceToday;
    final canIn = att == null;
    final canOut = att != null && att.checkOut == null;
    return AppPage(
      title: 'Marcar asistencia',
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (state.offlineMode)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OfflineBanner(
                pending: state.pendingAttendance,
                onSync: state.pendingAttendance > 0
                    ? () => context.read<AppState>().syncAttendanceNow()
                    : null,
              ),
            ),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              children: [
                Text(
                  DateFormat('HH:mm:ss').format(_now),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 46,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                    letterSpacing: 1.5,
                  ),
                ),
                Text(
                  DateFormat("EEEE d 'de' MMMM 'de' yyyy", 'es').format(_now),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            const Text('Ingreso', style: AppText.label),
                            const SizedBox(height: 4),
                            Text(
                              att?.checkIn == null
                                  ? '—'
                                  : timeOnly(att!.checkIn),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 38, color: AppColors.border),
                      Expanded(
                        child: Column(
                          children: [
                            const Text('Salida', style: AppText.label),
                            const SizedBox(height: 4),
                            Text(
                              att?.checkOut == null
                                  ? '—'
                                  : timeOnly(att!.checkOut),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  text: canIn
                      ? 'Marcar ingreso'
                      : (canOut ? 'Marcar salida' : 'Asistencia completa'),
                  icon: canIn
                      ? Icons.login
                      : (canOut ? Icons.logout : Icons.check_circle_outline),
                  color: canIn
                      ? AppColors.success
                      : (canOut ? AppColors.error : AppColors.textSecondary),
                  loading: _working,
                  onPressed: canIn
                      ? () => _mark('in')
                      : (canOut ? () => _mark('out') : null),
                ),
                const SizedBox(height: 8),
                const Text(
                  'La hora se registra al momento de marcar, aunque se envíe después.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: state.offlineMode,
              onChanged: (v) => context.read<AppState>().setOffline(v),
              activeTrackColor: AppColors.primary,
              title: const Text(
                'Simular sin conexión',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              subtitle: const Text(
                'Para demostrar el guardado local y la sincronización posterior.',
                style: TextStyle(fontSize: 11),
              ),
              secondary: Icon(
                state.offlineMode ? Icons.cloud_off : Icons.cloud_done_outlined,
                color: state.offlineMode ? AppColors.error : AppColors.success,
              ),
            ),
          ),
          if (state.pendingAttendance > 0) ...[
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.sync_problem, color: AppColors.warning),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${state.pendingAttendance} registro(s) pendiente(s) de sincronizar.',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: state.syncing
                        ? null
                        : () => context.read<AppState>().syncAttendanceNow(),
                    child: Text(state.syncing ? 'Enviando…' : 'Sincronizar'),
                  ),
                ],
              ),
            ),
          ],
          if (state.syncError != null) ...[
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.cloud_off, color: AppColors.warning),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      state.syncError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          const SectionTitle('Últimos registros'),
          const SizedBox(height: 10),
          if (state.attendanceHistory.isEmpty)
            const EmptyState(
              message: 'Aún no hay marcas registradas.',
              icon: Icons.history,
            )
          else
            ...state.attendanceHistory
                .take(10)
                .map(
                  (a) => AppCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            DateFormat(
                              'EEE d MMM',
                              'es',
                            ).format(DateTime.parse(a.date)),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          '${timeOnly(a.checkIn)} - ${timeOnly(a.checkOut)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (!a.synced)
                          const Icon(
                            Icons.cloud_off,
                            size: 14,
                            color: AppColors.warning,
                          )
                        else
                          const Icon(
                            Icons.cloud_done_outlined,
                            size: 14,
                            color: AppColors.success,
                          ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class MyHoursScreen extends StatelessWidget {
  const MyHoursScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final days = state.attendanceHistory.where((a) => a.checkIn != null).length;
    final extra = days > 5 ? (days - 5) * 1.5 : 0.0;
    return AppPage(
      title: 'Mis horas',
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: KpiCard(
                  label: 'Días trabajados',
                  value: '$days',
                  icon: Icons.calendar_today,
                  color: AppColors.personal,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: KpiCard(
                  label: 'Horas extras',
                  value: extra.toStringAsFixed(1),
                  icon: Icons.more_time,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const SectionTitle('Detalle por día'),
          const SizedBox(height: 10),
          if (state.attendanceHistory.isEmpty)
            const EmptyState(
              message: 'Sin marcas en el mes.',
              icon: Icons.schedule,
            )
          else
            ...state.attendanceHistory.map((a) {
              final inTime = a.checkIn == null
                  ? null
                  : DateTime.tryParse(a.checkIn!);
              final outTime = a.checkOut == null
                  ? null
                  : DateTime.tryParse(a.checkOut!);
              final hours = inTime != null && outTime != null
                  ? outTime.difference(inTime).inMinutes / 60
                  : 0.0;
              return AppCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat(
                              'EEEE d MMM',
                              'es',
                            ).format(DateTime.parse(a.date)),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${timeOnly(a.checkIn)} - ${timeOnly(a.checkOut)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      hours > 0 ? '${hours.toStringAsFixed(1)} h' : '—',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: hours > 9 ? AppColors.success : AppColors.text,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class MyPayslipsScreen extends StatelessWidget {
  const MyPayslipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final months = ['Noviembre 2026', 'Octubre 2026', 'Setiembre 2026'];
    return AppPage(
      title: 'Mis boletas',
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const AppCard(
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: AppColors.primary),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Boletas de ejemplo. En la versión final las genera RR.HH. desde la web.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...months.map(
            (m) => AppCard(
              margin: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.finanzas.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      color: AppColors.finanzas,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Text(
                          'Neto: S/ 1,850.00',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(m),
                        content: const Text(
                          'Vista previa de boleta PDF (simulada para la demo).',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cerrar'),
                          ),
                        ],
                      ),
                    ),
                    child: const Text('Ver PDF'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
